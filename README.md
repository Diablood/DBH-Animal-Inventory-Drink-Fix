# DBH Animal Inventory Drink Fix

Version: **0.1.0**  
RimWorld: **1.6**  
Author: **Diablood**

## Purpose

This compatibility/fix mod addresses a Dub's Bad Hygiene thirst issue affecting animals that have an inventory (for example trained hauling animals).

DBH may select a thirst-compatible drink that is already inside the animal's inventory. Vanilla `JobDriver_Ingest` recognizes inventory ingestion, but only uses the inventory-specific preparation path for `ToolUser` pawns. Animals are `NonToolUser`, so the vanilla path tries to reserve and walk to an unspawned Thing located inside the animal's own inventory. The animal can then repeatedly fail the ingest job and remain stuck while its needs continue to deteriorate.

## Fix

For an animal whose current ingest target:

1. is in that same animal's inventory; and
2. has `DubsBadHygiene.WaterExt`; and
3. has `SeekForThirst = true`;

this mod replaces only the non-tool-user preparation step with vanilla `Toils_Misc.TakeItemFromInventoryToCarrier`.

The actual ingestion and DBH thirst handling remain unchanged.

## Dependencies

- Harmony
- Dub's Bad Hygiene
- RimWorld 1.6

Recommended load order:

1. Harmony
2. Dub's Bad Hygiene
3. DBH Animal Inventory Drink Fix

## Build

The project uses portable NuGet reference assemblies for RimWorld 1.6 and Harmony, so no local game path is required for compilation.

From a Windows command prompt:

```bat
build.cmd
```

The compiled DLL is written to:

```text
1.6\Assemblies\DBHAnimalInventoryDrinkFix.dll
```

## Initial test checklist

- Animal without inventory: unchanged DBH behavior.
- Animal with empty inventory: unchanged DBH behavior.
- Trained hauling animal with a DBH water bottle in inventory: drinks it instead of becoming stuck.
- Several water bottles in inventory: consumes normally without deleting the rest of the stack unexpectedly.
- Normal food in animal inventory: not affected by this patch.
- Human colonists: not affected by this patch.
- A third-party drink using DBH `WaterExt` + `SeekForThirst=true`: eligible for the same fix.
- Save/reload while animals have water in inventory.

## Scope

The mod intentionally contains no new NeedDef, HediffDef, ThingDef or persistent game component. It only applies a runtime Harmony patch.
