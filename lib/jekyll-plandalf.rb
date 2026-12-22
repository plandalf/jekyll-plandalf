# frozen_string_literal: true

require 'jekyll'
require 'cgi'
require 'strscan'

# Validate at build time, before any untrusted text reaches the layout.
module Plandalf
  HOST = /\A(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+plandalf\.dev\z/i
  MODES = %w[live test].freeze
  OPTIONS = {
    'plandalf_buy_button' => {
      'frame' => %w[modal slideout bottom fullscreen], 'mode' => MODES,
      'size' => %w[compact standard wide fullscreen], 'align' => %w[left centre right],
      'timer' => nil, 'label' => nil, 'class' => nil
    },
    'plandalf_checkout' => { 'mode' => MODES },
    'plandalf_deadline_timer' => { 'frame' => %w[inline bar banner] }
  }.freeze

  def self.markers(site)
    site.instance_variable_get(:@plandalf_markers) || site.instance_variable_set(:@plandalf_markers, [])
  end

  def self.config(site)
    config = { 'host' => 'admin.plandalf.dev', 'mode' => 'live', 'load_on_every_page' => false }
    input = site.config.fetch('plandalf', {})
    unless input.is_a?(Hash) && (input.keys - config.keys).empty?
      raise "_config.yml use only #{config.keys.join(', ')} under plandalf"
    end

    config.merge!(input)
    validate(config)
    config
  end

  def self.validate(config)
    host = config['host']
    unless host.is_a?(String) && host.size <= 253 && HOST.match?(host)
      raise '_config.yml use a host like shop.plandalf.dev'
    end
    raise '_config.yml choose live or test' unless MODES.include?(config['mode'])
    raise '_config.yml set load_on_every_page to true or false' unless [true,
                                                                        false].include?(config['load_on_every_page'])
  end

  # Quoted arguments keep labels with spaces and punctuation intact.
  class Tag < Liquid::Tag
    def render(context)
      @file = context.registers[:page]['path']
      config = Plandalf.config(context.registers[:site])
      args = arguments
      mode = args.fetch('mode', config['mode'])
      html = markup(args, checkout_slug(args), mode)
      marker(context.registers[:site], html)
    end

    private

    def marker(site, html)
      markers = Plandalf.markers(site)
      markers << html
      %(<span data-plandalf-marker="#{markers.size - 1}"></span>)
    end

    def checkout_slug(args)
      slug = args.fetch('slug', '').sub(%r{\Ahttps?://[^/\s?#]+/(?:[^?#\s]*/)?([\w-]+)/?(?:[?#]\S*)?\z}, '\1')
      raise "#{@file} use slug=\"spring-sale\" or a Checkout link" unless /\A[\w-]+\z/.match?(slug)

      slug
    end

    def markup(args, slug, mode)
      case @tag_name
      when 'plandalf_checkout'
        %(<div data-plandalf-mount="#{slug}" data-plandalf-mode="#{mode}" style="isolation: isolate"></div>)
      when 'plandalf_deadline_timer'
        %(<div data-plandalf-promo="#{slug}" data-plandalf-frame="#{args.fetch('frame', 'inline')}"></div>)
      else
        button(args, slug, mode)
      end
    end

    def arguments
      scanner = StringScanner.new(@markup.strip)
      args = {}
      rules = OPTIONS.fetch(@tag_name).merge('slug' => nil)
      read_option(scanner, args, rules) until scanner.eos?
      args
    end

    def read_option(scanner, args, rules)
      scanner.scan(/(\w+)=(["'])(.*?)\2(?:\s+|\z)/) || raise("#{@file} use slug=\"course\" and quoted options")
      key = scanner[1]
      value = scanner[3]
      check_key(args, rules, key)
      check_value(rules[key], key, value)
      args[key] = value
    end

    def check_key(args, rules, key)
      raise "#{@file} use #{rules.keys.join(', ')} once each" if args.key?(key) || !rules.key?(key)
    end

    def check_value(choices, key, value)
      raise "#{@file} enter text for #{key}" if value.strip.empty?
      raise "#{@file} choose #{key} from #{choices.join(', ')}" if choices && !choices.include?(value)
      raise "#{@file} use timer=\"spring-sale\"" if key == 'timer' && !/\A[\w-]+\z/.match?(value)
    end

    def button(args, slug, mode)
      align = args.fetch('align', 'left').sub('centre', 'center')
      css = CGI.escapeHTML(args.fetch('class', 'plandalf-buy'))
      label = CGI.escapeHTML(args.fetch('label', 'Buy now'))
      attrs = %(data-plandalf-present="#{slug}" data-plandalf-mode="#{mode}")
      attrs << %( data-plandalf-frame="#{args.fetch('frame', 'modal')}")
      attrs << %( data-plandalf-size="#{args['size']}") if args['size']
      attrs << %( data-plandalf-apply-promo="#{args['timer']}") if args['timer']
      %(<div style="text-align:#{align}"><button type="button" class="#{css}" #{attrs}>#{label}</button></div>)
    end
  end

  OPTIONS.each_key { |name| Liquid::Template.register_tag(name, Tag) }

  Jekyll::Hooks.register %i[pages documents], :post_render do |page|
    next unless page.output_ext == '.html'

    config = Plandalf.config(page.site)
    page.output.gsub!(%r{<p>(.*?)</p>}m) do |paragraph|
      body = Regexp.last_match(1)
      body.include?('data-plandalf-marker=') ? "<div>#{body}</div>" : paragraph
    end
    markers = Plandalf.markers(page.site)
    page.output.gsub!(%r{<span data-plandalf-marker="(\d+)"></span>}) do |marker|
      markers.fetch(Regexp.last_match(1).to_i, marker)
    end
    next unless config['load_on_every_page'] || page.output.match?(/ data-plandalf-(present|mount|promo)=/)

    script = %(<script async src="https://#{config['host']}/js/plandalf-sdk.js"></script>)
    page.output.sub!(%r{</body>}i) { |closing| script + closing } || page.output.concat(script)
  end
end
