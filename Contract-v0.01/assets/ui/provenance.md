# World map provenance

Made with Natural Earth. The 1:110m land geometry is public domain under [Natural Earth's terms](https://www.naturalearthdata.com/about/terms-of-use/).

Source: [ne_110m_land.geojson](https://github.com/nvkelso/natural-earth-vector/blob/master/geojson/ne_110m_land.geojson), downloaded October 8, 2026. Vendored file SHA256: `9E0729EE253CA7D7A5C4AE9395FB1902264C5377C52E224D13DD85010E2835D9`.

`verification/build-world-map.ps1` converts the source coordinates to local `world-map.svg` with an equirectangular extent of longitude -180 to 180, latitude 85 to -60. Antarctic land is excluded; holes use even-odd filling. UI tint and grid overlays are applied in Godot. The image-generation concept render is not used as a flattened game screen. Vendored data permits offline rebuilds.

For the 16-bit edition, `scripts/retro_theme.gd` rasterizes the same vendored GeoJSON into a cached 275x135 geographic texture, preserving polygon holes. The live menus use this nearest-filtered pixel map; the earlier SVG remains archived.
