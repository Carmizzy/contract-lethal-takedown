# Character Select layout revision — October 8, 2026

Approved with Execute Order, 66. The live UI now has four rectangular slots, green Hunters/red Targets column headers, a narrower translucent gray preview panel with Irwin shifted left, a raised centered title without the game-name subtitle, and a recognizable world map. Irwin's actual stance asset and original menu navigation remain functional.

The geographic background uses 119 Natural Earth land polygons with source coordinates, replacing the old rough hand-drawn blobs. The local SVG and source GeoJSON are vendored for offline use. See assets/ui/provenance.md for terms, source hash and rebuild instructions.

The rectangular corner-selection regression was observed failing with the old diamond geometry and then passing after the UI hit regions changed. verification/run-tests.ps1 completed with exit 0: all 13 suites pass. verification/render-irwin.ps1 completed with exit 0: asset import, character/notice rendering, fighter pose rendering, 1000x800 resize rendering and rectangle/back mouse targets pass. The resized capture was visually inspected for preview containment, title, faction labels, rectangular slots, geographic silhouette and dossier legibility.

October 8 extension: the separate versus-bot selector, Stage Select, and playable Motel fight are now integrated. The second stage remains locked as requested. References images (2).jpg and images (3).jpg and the supplied Motel folder were inspected before implementation. All 16 suites and the updated GPU/1000x800 checks pass; see stage-results.md for current evidence. Geographic world map names and existing workspace paths retain their geographical/filesystem meanings.
