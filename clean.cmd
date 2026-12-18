@echo off
setlocal
if exist "%~dp01.6\Assemblies\DBHAnimalInventoryDrinkFix.dll" del /q "%~dp01.6\Assemblies\DBHAnimalInventoryDrinkFix.dll"
if exist "%~dp01.6\Assemblies\DBHAnimalInventoryDrinkFix.pdb" del /q "%~dp01.6\Assemblies\DBHAnimalInventoryDrinkFix.pdb"
if exist "%~dp01.7\Assemblies\DBHAnimalInventoryDrinkFix.dll" del /q "%~dp01.7\Assemblies\DBHAnimalInventoryDrinkFix.dll"
if exist "%~dp01.7\Assemblies\DBHAnimalInventoryDrinkFix.pdb" del /q "%~dp01.7\Assemblies\DBHAnimalInventoryDrinkFix.pdb"
if exist "%~dp0Source\DBHAnimalInventoryDrinkFix\bin" rmdir /s /q "%~dp0Source\DBHAnimalInventoryDrinkFix\bin"
if exist "%~dp0Source\DBHAnimalInventoryDrinkFix\obj" rmdir /s /q "%~dp0Source\DBHAnimalInventoryDrinkFix\obj"
echo Nettoyage termine.
