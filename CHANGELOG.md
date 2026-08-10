# Changelog

## 0.1.0

- Initial development version.
- Fix animals becoming stuck when Dub's Bad Hygiene selects a thirst drink located in their own inventory.
- Restrict the patch to animals and DBH thirst-compatible ingestibles (`WaterExt.SeekForThirst = true`).
- Reuse RimWorld's vanilla inventory-to-carrier ingestion toil rather than implementing custom thirst logic.
