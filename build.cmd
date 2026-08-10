@echo off
setlocal EnableExtensions
pushd "%~dp0"

echo [INFO] Compilation de DBH Animal Inventory Drink Fix...
echo [INFO] Les references RimWorld/Harmony sont restaurees via NuGet.
echo.

dotnet build "Source\DBHAnimalInventoryDrinkFix\DBHAnimalInventoryDrinkFix.csproj" -c Release
if errorlevel 1 (
  popd
  exit /b %errorlevel%
)

echo.
echo [OK] DLL generee dans :
echo      %~dp01.6\Assemblies\DBHAnimalInventoryDrinkFix.dll

popd
exit /b 0
