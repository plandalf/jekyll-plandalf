# frozen_string_literal: true

Gem::Specification.new do |s|
  s.name = 'jekyll-plandalf'
  s.version = '1.0.0'
  s.authors = ['Mitchell Flindell']
  s.summary = 'Plandalf Buy buttons, Checkouts and Deadline timers for Jekyll'
  s.homepage = 'https://github.com/plandalf/jekyll-plandalf'
  s.license = 'MIT'
  s.files = Dir['lib/*.rb', '_includes/*.html', 'README.md', 'LICENSE', 'CHANGELOG.md', 'logo.png']
  s.required_ruby_version = '>= 3.1'
  s.add_dependency 'jekyll', '~> 4.0'
  s.metadata['rubygems_mfa_required'] = 'true'
end
