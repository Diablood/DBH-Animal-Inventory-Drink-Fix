# Changelog

## 0.2.0

- Add a .NET 10 build for RimWorld 1.7 and Harmony 3.
- Keep a .NET Framework 4.7.2 build for RimWorld 1.6.
- Select the matching assembly for each RimWorld version.
- Update the Workshop preview for RimWorld 1.7.
- Add a PowerShell script for verified local test installations with backups.

## 0.1.0

- Initial development version.
- Fix animals becoming stuck when Dub's Bad Hygiene selects a thirst drink located in their own inventory.
- Restrict the patch to animals and DBH thirst-compatible ingestibles (`WaterExt.SeekForThirst = true`).
- Reuse RimWorld's vanilla inventory-to-carrier ingestion toil rather than implementing custom thirst logic.
