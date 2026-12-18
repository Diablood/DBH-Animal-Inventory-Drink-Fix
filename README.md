# DBH Animal Inventory Drink Fix

- Version **0.2.0**
- RimWorld **1.6 and 1.7**
- Author **Diablood**

[Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3781253158) · [Changelog](CHANGELOG.md)

![DBH Animal Inventory Drink Fix](About/Preview.png)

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
- RimWorld 1.6 or 1.7

Recommended load order:

1. Harmony
2. Dub's Bad Hygiene
3. DBH Animal Inventory Drink Fix

## Build

Install the .NET 10 SDK. The build restores the RimWorld and Harmony reference assemblies from NuGet.

From a Windows command prompt:

```bat
build.cmd
```

| RimWorld | Target | RimWorld reference | Harmony reference | Assembly |
|---|---|---|---|---|
| 1.6 | `net472` | `Krafs.Rimworld.Ref` 1.6.4871 | `Lib.Harmony.Ref` 2.4.2 | `1.6/Assemblies/DBHAnimalInventoryDrinkFix.dll` |
| 1.7 | `net10.0` | `Krafs.Rimworld.Ref` 1.7.5028 | `Lib.Harmony.Ref` 3.0.0-rc.11 | `1.7/Assemblies/DBHAnimalInventoryDrinkFix.dll` |

`LoadFolders.xml` selects the assembly for the current game version. For a build against the installed 1.7 binaries, set `RimWorld17Dir` to the directory containing the game's `Assembly-CSharp.dll` and `Harmony17Assembly` to the path to the installed 1.7 `0Harmony.dll` before running `build.cmd`. Use `build.cmd -t:Rebuild` before QA.

### Local test installation

Close RimWorld and run the following PowerShell command from the repository after building. Replace the example path with your RimWorld Mods directory.

```powershell
.\deploy.ps1 -RimWorldModsDir 'D:\SteamLibrary\steamapps\common\RimWorld\Mods'
```

The script verifies the installed files, preserves the Workshop ID and backs up an existing local installation in `DBHDrinkFix-test-backups` beside `Mods`.

## Validation

The author confirmed that version 0.2.0 passed in-game testing on RimWorld 1.7. The last confirmed in-game test on RimWorld 1.6 used version 0.1.0.

The local RimWorld 1.7.5037 rev1386 assemblies expose the parameterless `JobDriver_Ingest.PrepareToIngestToils_NonToolUser` returning `IEnumerable<Toil>`. The non-tool-user path still reserves and walks to its target. The tool-user path still uses `Toils_Misc.TakeItemFromInventoryToCarrier(Pawn, TargetIndex)`. Dubs Bad Hygiene 3.2.3260 uses `JobDefOf.Ingest` for eligible inventory drinks and its `WaterExt.SeekForThirst` is a Boolean field. The installed Harmony mod 3.0.5.0 supplies Harmony 3.0.0-rc.11 for 1.7 and Harmony 2.4.3 for 1.6.

The Release rebuild succeeded for both targets with zero errors and warnings. Harmony registered and removed the compiled prefix successfully outside the game using the RimWorld 1.7.5037 and 1.7.5041 assemblies.

### Manual test procedure

1. Enable Harmony, Dubs Bad Hygiene and this fix in the recommended order. Start the game and check the log for the `v0.2.0 loaded` message and for XML, assembly or Harmony errors.
2. Enable animal thirst in DBH. Use a trained hauling animal carrying a DBH water bottle in its own inventory. Let it get thirsty without a competing water source nearby. Verify that it consumes a bottle, its thirst improves and it resumes its normal jobs.
3. Save and reload with water still in the animal's inventory, then repeat. On 1.6, also load a copy of the save previously used to validate 0.1.0.

Additional cases include empty or absent inventories, a stack of bottles, normal food, a human colonist and a third-party drink with `WaterExt.SeekForThirst` enabled.

## Workshop preview

The ribbon in `About/Preview.png` displays 1.7. The PNG is 681,291 bytes and the build enforces a limit below 1,000,000 bytes. Keep `About/PublishedFileId.txt` when staging a local copy. Before any authorized Workshop update, verify that the staged preview and any release package contain the approved image. [Steamworks preview documentation](https://partner.steamgames.com/doc/api/ISteamUGC#SetItemPreview)

## Scope

The mod intentionally contains no new NeedDef, HediffDef, ThingDef or persistent game component. It only applies a runtime Harmony patch.
