param(
    [string]$CommitMsg = "Update coop mods"
)

$modsRoot = "D:\SteamLibrary\steamapps\common\PAYDAY 2\mods"
$repoDir = $PSScriptRoot
$zipsDir = Join-Path $repoDir "zips"
$rawZipBase = "https://raw.githubusercontent.com/VanguardLabs-DG/pd2-coop-mods/main/zips"

$targets = @(
    @{ Folder = "CrewCommander";    Ident = "CoopCrewCommander";    Zip = "CrewCommander.zip" },
    @{ Folder = "Monkeepers";       Ident = "CoopMonkeepers";       Zip = "Monkeepers.zip" },
    @{ Folder = "Keepers";          Ident = "CoopKeepers";          Zip = "Keepers.zip" },
    @{ Folder = "Iter";             Ident = "CoopIter";             Zip = "Iter.zip" },
    @{ Folder = "BeardLib";         Ident = "CoopBeardLib";         Zip = "BeardLib.zip" },
    @{ Folder = "SilentDLCUnlocker";Ident = "CoopSilentDLCUnlocker";Zip = "SilentDLCUnlocker.zip" }
)

$metaList = @()
foreach ($t in $targets) {
    $modTxt = Get-Content -Raw (Join-Path $modsRoot "$($t.Folder)\mod.txt") | ConvertFrom-Json
    $zipPath = Join-Path $zipsDir $t.Zip
    if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
    tar.exe -a -c -f $zipPath -C $modsRoot $t.Folder
    $metaList += [PSCustomObject]@{
        ident = $t.Ident
        version = [string]$modTxt.version
        download_url = "$rawZipBase/$($t.Zip)"
    }
}

[System.IO.File]::WriteAllText((Join-Path $repoDir "meta.json"), ($metaList | ConvertTo-Json -Depth 5), [System.Text.UTF8Encoding]::new($false))

Push-Location $repoDir
git add -A
git commit -m $CommitMsg
git push origin main
Pop-Location
