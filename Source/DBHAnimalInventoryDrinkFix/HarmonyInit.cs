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
            new Harmony(HarmonyId).PatchAll();
            Log.Message("[DBH Animal Inventory Drink Fix] v0.1.0-dev loaded.");
        }
    }
}
