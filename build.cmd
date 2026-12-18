@echo off
setlocal EnableExtensions
pushd "%~dp0"

echo [INFO] Compilation de DBH Animal Inventory Drink Fix...
if not exist "About\Preview.png" (
  echo [ERREUR] About\Preview.png est introuvable.
  popd
  exit /b 1
)
for %%I in ("About\Preview.png") do (
  if %%~zI GEQ 1000000 (
    echo [ERREUR] About\Preview.png doit faire moins de 1000000 octets.
    popd
    exit /b 1
  )
)

dotnet build "Source\DBHAnimalInventoryDrinkFix\DBHAnimalInventoryDrinkFix.csproj" -c Release %*
if errorlevel 1 (
  popd
  exit /b %errorlevel%
)

echo.
echo [OK] DLL generee dans :
echo      %~dp01.6\Assemblies\DBHAnimalInventoryDrinkFix.dll
echo      %~dp01.7\Assemblies\DBHAnimalInventoryDrinkFix.dll

popd
exit /b 0
