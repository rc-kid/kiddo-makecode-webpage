# kidDo MakeCode Arcade editor

The MakeCode Arcade editor for kidDo, served on GitHub Pages at https://makecode.kid-do.org.

The site isn't in this repo. Each release carries it as `static-site.tar.gz`, and publishing a release deploys it
(`.github/workflows/deploy.yml`). To go back to an older version, run the workflow by hand with that release's tag.

## Updating the site

The site is built from clones of rc-kid's forks of `pxt`, `pxt-arcade` and `pxt-common-packages`, expected next to this
repo (or set `KIDDO_ARCADE` to their folder):

    ./build-static-site.sh       # into ./static-site, about 6 minutes (see the script for the branches)
    ./publish-static-site.sh     # packs ./static-site and creates a release, which deploys it

`static-site/` and `build-logs/` stay out of git. To try a build locally: `python3 -m http.server -d static-site 3253`.

## Setup (once)

- Settings > Pages > Source: **GitHub Actions**.
- Settings > Pages > Custom domain: `makecode.kid-do.org`, then **Enforce HTTPS** once the certificate is there.
- DNS: a `CNAME` record `makecode` → `rc-kid.github.io`.
