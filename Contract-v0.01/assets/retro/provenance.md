# Original pixel presentation

Created locally for Contract: Lethal Takedown on October 8, 2026. No external asset pack, image-generation service, paid resource or new runtime dependency is used by this overhaul.

- `scripts/retro_scenery.gd`: original 320x180 outpost, terminal room and Motel raster backgrounds, using the user's existing location references for context.
- `fighters/irwin/pixel_frames.gd`: original 96x96 Irwin rig and keyed animation families, preserving the user's character details and straight didgeridoo.
- `scripts/retro_theme.gd`: original 5x7 bitmap alphabet and shared UI rendering. The geographic map alone derives from vendored public-domain Natural Earth geometry; see ../ui/provenance.md.
- `fighters/irwin/projectile.gd` and `fighter_visual.gd`: original pixel effects and combat presentation.

Textures are generated and cached in memory. Earlier reference art and builders remain intact but are no longer the live scenery/fighter renderer. This is 16-bit-inspired artwork, not a hardware-emulation claim. Related attacks share animation families; detailed bespoke clips for all 44 moves and final sound design remain future work.
