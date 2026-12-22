# Plandalf for Jekyll

Add a Buy button, display a Checkout on the page or show a Deadline timer in Jekyll. Sellers need a [Plandalf account](https://plandalf.com). Free for your first $2k in sales.

The browser loads Plandalf’s script at `https://<host>/js/plandalf-sdk.js` asynchronously once on pages with an element. Set `load_on_every_page` to true to load it on every page. The default is false. The SDK can request blocks.js and Checkout or timer data from Plandalf. The build makes no Plandalf requests and needs no API key.

## Install

Use Jekyll 4.0 or later. Download `jekyll-plandalf-1.0.0.gem` from [v1.0.0](https://github.com/plandalf/jekyll-plandalf/releases/tag/v1.0.0). Remove any separate Plandalf script tag.

For your own build with Ruby 3.1 or later, run `gem install --local jekyll-plandalf-1.0.0.gem` with Jekyll already installed. If using Bundler, add `gem "jekyll-plandalf", "1.0.0"` to Gemfile and run `bundle install --local`. Append the plugin to your existing list in _config.yml.

```yaml
plugins: [jekyll-plandalf]
plandalf:
  host: your-shop.plandalf.dev
  mode: test
  load_on_every_page: false
```

## Use

Replace the sample slugs with your own.

```liquid
{% plandalf_buy_button slug="course" label="Buy the course" frame="modal" timer="spring" %}

{% plandalf_checkout slug="course" %}

{% plandalf_deadline_timer slug="spring" frame="inline" %}
```

- The Buy button opens a Checkout. Set label (default Buy now), frame (modal, slideout, bottom or fullscreen), size (compact, standard, wide or fullscreen), align (left, centre or right) and timer (the Deadline timer slug to apply). Change `class` to match your theme. The default is `plandalf-buy`, which has no styling of its own.
- Inline Checkout displays the form in the page. For either Checkout use a slug or paste a full Checkout link. Only the final path segment is used. Override mode with live or test on either element.
- Deadline timer shows a countdown. Use the timer slug and choose inline, bar or banner. **Deadline timers need your shop’s own host.** Replace your-shop.plandalf.dev with the hostname from the Checkout share script. The default is admin.plandalf.dev. Use a subdomain of plandalf.dev without a scheme, path or port.

## GitHub Pages without the gem

The [hosted plugin list](https://pages.github.com/versions/) excludes this gem. For the built-in Pages build, copy `_includes/plandalf.html` from the tagged source into the same path in your site. Keep the plandalf settings above and omit the plugin. Add `{% include plandalf.html type="script" %}` just before `</body>` in the outer layout once, after `{{ content }}`. Use these includes in place of the tags.

```liquid
{% include plandalf.html type="buy_button" slug="course" label="Buy the course" %}

{% include plandalf.html type="checkout" slug="course" %}

{% include plandalf.html type="deadline_timer" slug="spring" %}
```

For adjacent text, wrap the whole line in a div, for example `<div>Join today {% include plandalf.html type="buy_button" slug="course" %}</div>`. A missing include starting with `plandalf-error-` identifies a setting to correct in the filename. For your own GitHub Actions build with Jekyll 4, use the gem.

## Test and go live

The default mode is live. For test mode, add your site's address in Plandalf under Settings > Advanced > Test domains and connect a Stripe test account; without both the checkout is live even when you choose Test.

Set mode to test and rebuild. Check for the yellow Test mode strip before a test purchase. For launch, set mode to live, remove test overrides, rebuild and check the price as a signed-out buyer. See the [content security policy list](https://plandalf.com/docs/help/troubleshooting#csp).

## Removal and development

Remove the tags, plugin entry, settings and Gemfile entry, then run `gem uninstall jekyll-plandalf`. For Pages remove all include calls and the include file. Rebuild before deploying.

With Jekyll on PATH run `./test.sh` and `rubocop lib jekyll-plandalf.gemspec`. [MIT licence](LICENSE).
