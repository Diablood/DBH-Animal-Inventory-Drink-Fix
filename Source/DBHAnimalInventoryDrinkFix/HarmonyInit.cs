using HarmonyLib;
using Verse;

namespace DBHAnimalInventoryDrinkFix
{
    [StaticConstructorOnStartup]
    internal static class HarmonyInit
    {
        private const string HarmonyId = "diablood.dbhanimalinventorydrinkfix";

        static HarmonyInit()
        {
            var assembly = typeof(HarmonyInit).Assembly;
            new Harmony(HarmonyId).PatchAll(assembly);
            Log.Message($"[DBH Animal Inventory Drink Fix] v{assembly.GetName().Version.ToString(3)} loaded.");
        }
    }
}
