#!/bin/sh
set -eu
root=$PWD
tmp=$(mktemp -d)
trap 'find "$tmp" -depth -delete' EXIT
export RUBYLIB="$root/lib"
cd "$tmp"
echo 'plugins: [jekyll-plandalf]
plandalf:
  mode: live' >_config.yml
build(){ jekyll build >log 2>&1; }
page=index.md
plain=plain.md
out=_site
config=_config.yml
printf '%s\n' '---' 'permalink: /plain/' '---' 'Plain' >"$plain"
cat >"$page" <<'PAGE'
---
title: Home
---
# Aperture School

Course · $249

{% plandalf_buy_button slug="https://shop.test/c/course/?x=1" label="<img src=x onerror=alert(1)>" align="centre" size="wide" timer="spring" %}

{% plandalf_checkout slug="https://shop.test/c/course/?x=1" %}

{% plandalf_deadline_timer slug="https://shop.test/c/course/?x=1" %}

- {% plandalf_buy_button slug="https://shop.test/c/course/?x=1" label="<img src=x onerror=alert(1)>" align="centre" size="wide" timer="spring" %}
- {% plandalf_checkout slug="https://shop.test/c/course/?x=1" %}
- {% plandalf_deadline_timer slug="https://shop.test/c/course/?x=1" %}

Before {% plandalf_buy_button slug="https://shop.test/c/course/?x=1" label="<img src=x onerror=alert(1)>" align="centre" size="wide" timer="spring" %} after

Before {% plandalf_checkout slug="https://shop.test/c/course/?x=1" %} after

Before {% plandalf_deadline_timer slug="https://shop.test/c/course/?x=1" %} after

[Plain](/plain/)
PAGE
build || { cat log; exit 1; }
file="$out/index.html"
grep -q Plain "$out/plain/index.html"
! grep -q plandalf-sdk "$out/plain/index.html" || exit 1
test "$(grep -o plandalf-sdk "$file" | wc -l)" -eq 1
for attr in present mount promo; do
  test "$(grep -o "data-plandalf-$attr=" "$file" | wc -l)" -eq 3
done
grep -q '&lt;img' "$file"
! grep -Eq '<img|&lt;div|<p>Before <div' "$file" || exit 1
echo '  load_on_every_page: true' >>"$config"
build
grep -q plandalf-sdk "$out/plain/index.html"
cp "$page" good
for bad in 'slug="bad slug"' 'slug="ok" frame="bad"'; do
  echo "---
title: Bad
---
{% plandalf_buy_button $bad %}" >"$page"
  if build; then exit 1; fi
  grep -q index.md log
done
cp good "$page"
echo '  host: evil.test' >>"$config"
if build; then exit 1; fi
grep -q "$config" log
echo Passed
