using System;
using System.Collections.Generic;
using System.Reflection;
using HarmonyLib;
using RimWorld;
using Verse;
using Verse.AI;

namespace DBHAnimalInventoryDrinkFix
{
    /// <summary>
    /// RimWorld's vanilla JobDriver_Ingest handles inventory ingestion for ToolUsers,
    /// but its NonToolUser path always tries to reserve and walk to the target.
    ///
    /// DBH can legitimately choose a thirst drink already stored in a trained animal's
    /// inventory. In that case the animal cannot walk to the unspawned inventory Thing,
    /// causing the ingest job to fail/repeat.
    ///
    /// This patch only replaces the NonToolUser preparation when all of these are true:
    /// - the pawn is an animal;
    /// - the ingestible is currently in that same pawn's inventory;
    /// - the ingestible has DubsBadHygiene.WaterExt with SeekForThirst enabled.
    ///
    /// Everything after preparation remains vanilla JobDriver_Ingest behavior.
    /// </summary>
    [HarmonyPatch(typeof(JobDriver_Ingest), "PrepareToIngestToils_NonToolUser")]
    internal static class Patch_JobDriver_Ingest_NonToolUser
    {
        private const string DbhWaterExtensionType = "DubsBadHygiene.WaterExt";

        private static bool Prefix(JobDriver_Ingest __instance, ref IEnumerable<Toil> __result)
        {
            Pawn pawn = __instance?.pawn;
            Job job = __instance?.job;
            Thing ingestible = job?.GetTarget(TargetIndex.A).Thing;

            if (pawn == null || ingestible == null)
            {
                return true;
            }

            if (pawn.RaceProps == null || !pawn.RaceProps.Animal)
            {
                return true;
            }

            if (pawn.inventory == null || !pawn.inventory.Contains(ingestible))
            {
                return true;
            }

            if (!IsDbhThirstDrink(ingestible))
            {
                return true;
            }

            __result = PrepareInventoryDrink(pawn);
            return false;
        }

        private static IEnumerable<Toil> PrepareInventoryDrink(Pawn pawn)
        {
            // Vanilla already uses this exact toil when a ToolUser consumes an item
            // directly from its inventory. Reuse it for the affected animal case.
            yield return Toils_Misc.TakeItemFromInventoryToCarrier(pawn, TargetIndex.A);
        }

        private static bool IsDbhThirstDrink(Thing thing)
        {
            List<DefModExtension> extensions = thing?.def?.modExtensions;
            if (extensions == null)
            {
                return false;
            }

            for (int i = 0; i < extensions.Count; i++)
            {
                DefModExtension extension = extensions[i];
                Type extensionType = extension?.GetType();

                if (extensionType?.FullName != DbhWaterExtensionType)
                {
                    continue;
                }

                FieldInfo field = AccessTools.Field(extensionType, "SeekForThirst");
                if (field != null && field.FieldType == typeof(bool))
                {
                    return (bool)field.GetValue(extension);
                }

                PropertyInfo property = AccessTools.Property(extensionType, "SeekForThirst");
                if (property != null && property.PropertyType == typeof(bool) && property.CanRead)
                {
                    return (bool)property.GetValue(extension, null);
                }

                // WaterExt exists, but its API no longer exposes the expected flag.
                // Fail closed so a future DBH update cannot broaden this patch silently.
                return false;
            }

            return false;
        }
    }
}
