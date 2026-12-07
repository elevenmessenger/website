# Eleven Messenger — website

The marketing site for [Eleven Messenger](https://elevenmessenger.com), built
with [Eleventy](https://www.11ty.dev/) and served by Carloku.

## Develop

```sh
npm install
npm run serve   # local preview with live reload
npm run build   # build to ./_site
```

- Pages live in `src/`, sharing `src/_includes/base.njk`. They split in two:
  the marketing surface (home, features, families/communities/business,
  security, privacy) stays non-technical, and `/about/` is the hub that
  introduces the philosophy/infrastructure pages (story, openness, planet,
  planet-scale, nerds, why-eleven, everyone, self-host) — link nerdy things
  from About, not from the marketing pages.
- Styles are `src/styles.css`; design tokens are lifted from the product's own
  stylesheets (the app's "Classic" theme) so site and app read as one thing.
- `src/demo.css` frames the hero collage — real screenshots of the real apps
  (`src/assets/hero/`): the web app captured headlessly against a seeded demo
  space, the native Mac app's own window, and the iPhone app in the Simulator.
  When the product's look changes, re-capture rather than fake: seed a local
  instance over the real protocol, screenshot the real surfaces.
- `src/ambient.js` is the product's smoke-and-motes backdrop, CPU-capped
  (30fps, reduced particle counts, a single still frame under
  `prefers-reduced-motion`).
- `src/CNAME` pins the custom domain.

## Deploy

The site is a static app on Carloku: `eleven-website` on the `eleven`
account, served from every Carloku edge. From a clean checkout on `main`:

```sh
./deploy.sh
```

That runs `npm ci` and `npx @11ty/eleventy` (→ `_site`), then
`carlos deploy --kind static`, which ships the build, promotes it and waits
until the site serves it (every response carries `X-Carlos-Version: <sha>`).
Undo a bad deploy with `carlos rollback --account eleven --app eleven-website`.

Notes:

- `src/_redirects` is read by the edge, never served: it folds
  `www.elevenmessenger.com` into the apex and serves `404.html` for anything
  the build doesn't have.
- Page views and visitors are counted at the edge (`carlos analytics
  --account eleven --app eleven-website`): no cookies, no scripts, a daily
  salted visitor hash. The privacy page says so.
- DNS (DNSimple): the apex is an `ALIAS` to `edge.oncarlos.com` and `www` a
  `CNAME` to it, so both get Carloku's nearest healthy edge. There is no
  IPv6 yet (requested on the platform as carlos/platform#1775).
- The planet-scale guide under `src/infrastructure/` is mirrored from
  [`elevenmessenger/messenger`](https://github.com/elevenmessenger/messenger)
  (`docs/planet-scale-guide/`, the real source). Refresh it before deploying
  with that repo's `tools/sync-guide-to-website.sh <this-checkout>`, commit the
  change to `main`, then run `./deploy.sh`.
- `deploy-gh-pages.sh` is the old GitHub Pages path, kept only while DNS can
  still be rolled back to Pages. Delete it, `src/CNAME` and the `gh-pages`
  branch once the Carloku move has soaked.
