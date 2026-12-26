# Application logos

- `moondesk.svg`, `moonrobo.svg`, `moontown.svg`, `moonbird.svg`, `moonos.svg`,
  `moonrend.svg` and `lunagrad.svg` match `vectie.github.io` commit `7b706c1`
  under `docs/public/logos/`. Keep the original geometry, palette and
  proportions on a light background.
- `comfyui.svg`: ComfyUI's official `comfy-logo-single.svg` from
  https://github.com/Comfy-Org/ComfyUI_frontend/blob/main/public/assets/images/comfy-logo-single.svg
  (retrieved 2026-10-15). Used to identify the separately operated application.

The signed-in catalog determines which clients appear. Adding artwork never
registers a client, grants access, or installs an application on a managed node.
The existing `desktop-workspace` client uses `moondesk.svg`. Other clients
use their lowercase client ID as the filename stem. Clients without artwork
show the first two characters of their display name.

Run `sh scripts/build-browser-bundles.sh` after updating an SVG. Ship the
generated `enterprise/apps/` directory with the page and script. Each page
references the first 16 hexadecimal digits of the SVG's SHA-256. Keep both
revisions available during preload, activation and rollback, even if the JS
digest is unchanged. Check the staged pair with
`moon run scripts/test-browser-rollout.mbtx -- LOCAL_NGINX_IMAGE`.
