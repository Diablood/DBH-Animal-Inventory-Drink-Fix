param(
    [Parameter(Mandatory)]
    [string] $RimWorldModsDir
)

$ErrorActionPreference = 'Stop'
$mods = Get-Item -LiteralPath $RimWorldModsDir
if (!$mods.PSIsContainer -or $mods.Name -ne 'Mods') { throw 'Expected a RimWorld Mods directory.' }
$target = Join-Path $mods.FullName 'DBH-Animal-Inventory-Drink-Fix'
$work = Join-Path $mods.Parent.FullName 'DBHDrinkFix-test-backups'
$run = [guid]::NewGuid().ToString('N')
$stage = Join-Path $work "stage-$run"
$backup = Join-Path $work "previous-$run"
$idFile = 'About/PublishedFileId.txt'
$metadata = ([xml](Get-Content -Raw -LiteralPath "$PSScriptRoot/About/About.xml")).ModMetaData
$folders = ([xml](Get-Content -Raw -LiteralPath "$PSScriptRoot/LoadFolders.xml")).loadFolders
$files = @('About/About.xml', 'About/Preview.png', 'About/ModIcon.png', $idFile, 'LoadFolders.xml')
foreach ($version in '1.6','1.7') {
    $dll = "$version/Assemblies/DBHAnimalInventoryDrinkFix.dll"
    $assembly = [Reflection.AssemblyName]::GetAssemblyName("$PSScriptRoot/$dll")
    if ($assembly.Version.ToString(3) -ne $metadata.modVersion -or
        $folders."v$version".li -ne $version -or $version -notin $metadata.supportedVersions.li) {
        throw "Check build and metadata for $version."
    }
    $files += $dll
}
if ((Get-Item -LiteralPath "$PSScriptRoot/About/Preview.png").Length -ge 1000000) {
    throw 'Preview exceeds the size budget.'
}
$existing = Test-Path -LiteralPath $target
if ($existing) {
    $installed = ([xml](Get-Content -Raw -LiteralPath "$target/About/About.xml")).ModMetaData
    if ($installed.packageId -ne $metadata.packageId -or (Get-Item -LiteralPath $target).LinkType) {
        throw "Unexpected installation at $target."
    }
}
$hashes = @{}
foreach ($file in $files) {
    $source = "$PSScriptRoot/$file"
    if ($file -eq $idFile -and (Test-Path -LiteralPath "$target/$idFile")) {
        $source = "$target/$idFile"
        if ((Get-Content -Raw -LiteralPath $source).Trim() -ne (Get-Content -Raw -LiteralPath "$PSScriptRoot/$idFile").Trim()) {
            throw 'Workshop IDs differ.'
        }
    }
    $destination = Join-Path $stage $file
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($destination))
    $hashes[$file] = (Get-FileHash -LiteralPath $source).Hash
    Copy-Item -LiteralPath $source -Destination $destination
}
if (Get-Process -Name RimWorld,RimWorldWin64 -ErrorAction SilentlyContinue) {
    throw 'Close RimWorld before deployment.'
}
if ($existing) {
    [IO.Directory]::Move($target, $backup)
    Write-Output "Backup: $backup"
}
$moved = $false
try {
    [IO.Directory]::Move($stage, $target)
    $moved = $true
    foreach ($file in $files) {
        if ((Get-FileHash -LiteralPath "$target/$file").Hash -ne $hashes[$file]) {
            throw "Verification failed for $file."
        }
    }
} catch {
    if ($moved) { [IO.Directory]::Move($target, $stage) }
    if ($existing) { [IO.Directory]::Move($backup, $target) }
    throw
}
Write-Output "Verified $($files.Count) files for v$($metadata.modVersion) in $target"
Write-Output "Workshop ID: $(Get-Content -LiteralPath "$target/$idFile")"
