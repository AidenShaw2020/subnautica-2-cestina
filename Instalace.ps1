# SPDX-License-Identifier: MIT
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$CestaHry,
    [Parameter(Mandatory)][string]$Repak
)

$ErrorActionPreference = 'Stop'
$game = (Resolve-Path -LiteralPath $CestaHry).Path
$repakExe = (Resolve-Path -LiteralPath $Repak).Path
$gameContent = Join-Path $game 'Subnautica2\Content'
$payload = Join-Path $PSScriptRoot 'payload\Game.locres'
$buildNumber = 141370
$version = Get-Content -Raw -LiteralPath (Join-Path $game 'version.json') | ConvertFrom-Json
if ($version.changelist -ne $buildNumber) {
    throw "Tento překlad vyžaduje sestavení $buildNumber. Nainstalováno je $($version.changelist)."
}
$archives = @(
    Join-Path $gameContent 'Paks\Subnautica2-WinGDK.pak'
    Join-Path $gameContent 'Paks\Subnautica2-Windows.pak'
) | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf }
if (@($archives).Count -ne 1) {
    throw 'Nelze jednoznačně najít původní archiv hry. Vyberte čistou instalaci Steamu nebo Xbox / PC Game Pass.'
}
$basePak = @($archives)[0]
if (Get-Process | Where-Object ProcessName -like '*Subnautica2*') {
    throw 'Před instalací ukončete hru.'
}
if ((Get-FileHash -LiteralPath $payload).Hash -ne '285B83A633567160655E6030809827885FE305C6481083556892ABF72E1F8590') {
    throw 'Kontrolní součet souboru payload\Game.locres nesouhlasí. Stáhněte ZIP z vydání znovu.'
}

$pakTarget = Join-Path $gameContent 'Paks\Subnautica2-Cestina_99_P.pak'
$locTargetDir = Join-Path $gameContent 'Localization\Game\cs'
$icuTarget = Join-Path $gameContent 'Internationalization'
foreach ($target in @($pakTarget, $locTargetDir, $icuTarget)) {
    if (Test-Path -LiteralPath $target) {
        throw "Cílová cesta už existuje: $target. Před instalací odeberte dřívější vydání modu."
    }
}

$stage = Join-Path $gameContent ('Cestina-instalace-' + [guid]::NewGuid().ToString('N'))
if ([IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($stage)) -ne $gameContent) {
    throw 'Neočekávaná cesta pracovního adresáře.'
}
$created = [System.Collections.Generic.List[string]]::new()
try {
    $null = New-Item -ItemType Directory -Path $stage
    $original = Join-Path $stage 'original'
    $metaArchivePath = 'Subnautica2/Content/Localization/Game/Game.locmeta'
    & $repakExe unpack --quiet --output $original --include 'Engine/Content/Internationalization' --include $metaArchivePath $basePak
    if ($LASTEXITCODE -ne 0) { throw 'Nepodařilo se načíst jazyková data z instalace hry.' }

    $icu = Join-Path $original 'Engine\Content\Internationalization'
    $csResource = Join-Path $icu 'icudt64l\lang\cs.res'
    if ((Get-FileHash -LiteralPath $csResource).Hash -ne '786BE7EBA4FF6E868B6AF3071858D3BC90091C150A6A7A5877681D46565DFBF4' -or
        (Get-ChildItem -LiteralPath $icu -Recurse -File | Measure-Object).Count -ne 3463) {
        throw 'Výchozí data ICU neodpovídají podporované verzi.'
    }
    $resource = [IO.File]::ReadAllBytes($csResource)
    $text = [Text.Encoding]::Unicode.GetString($resource)
    $word = -join ([char[]]@(0x010D, 0x0065, 0x0161, 0x0074, 0x0069, 0x006E, 0x0061))
    $index = $text.IndexOf($word, [StringComparison]::Ordinal)
    if ($index -lt 0 -or $text.IndexOf($word, $index + 1, [StringComparison]::Ordinal) -ge 0) {
        throw 'V datech ICU se nepodařilo jednoznačně najít název jazyka.'
    }
    # U+010D (lowercase) changes to U+010C (uppercase) in UTF-16LE.
    $resource[$index * 2] = 0x0C
    [IO.File]::WriteAllBytes($csResource, $resource)
    if ((Get-FileHash -LiteralPath $csResource).Hash -ne '5058F78D6C828C78AE57FB8029765BE8672400B99FFB7721C4651018E85B2B72') {
        throw 'Upravená data ICU neprošla kontrolou.'
    }

    $metaFile = Join-Path $original $metaArchivePath
    if ((Get-FileHash -LiteralPath $metaFile).Hash -ne '899E82ACACC8085A4CE8F77896DA748068C14F6D9C6E4BA01BCE0BC7148859BC') {
        throw 'Metadata lokalizace neodpovídají podporované verzi.'
    }
    $meta = [IO.File]::ReadAllBytes($metaFile)
    # LocMeta v2 for this build: the culture count is at offset 43.
    # The final four bytes hold an unrelated field and stay after the new entry.
    $meta[43] = 14
    [byte[]]$culture = [byte[]]@(3, 0, 0, 0, 99, 115, 0)
    [byte[]]$newMeta = $meta[0..173] + $culture + $meta[174..177]
    $pakStage = Join-Path $stage 'pak'
    $loc = Join-Path $pakStage 'Subnautica2\Content\Localization\Game'
    $cs = Join-Path $loc 'cs'
    $null = New-Item -ItemType Directory -Path $cs -Force
    Copy-Item -LiteralPath $payload -Destination (Join-Path $cs 'Game.locres')
    [IO.File]::WriteAllBytes((Join-Path $loc 'Game.locmeta'), $newMeta)
    $pak = Join-Path $stage 'Subnautica2-Cestina_99_P.pak'
    & $repakExe pack --quiet --version V11 $pakStage $pak
    if ($LASTEXITCODE -ne 0) { throw 'Nepodařilo se sestavit archiv modu.' }

    $null = New-Item -ItemType Directory -Path (Split-Path -Parent $locTargetDir) -Force
    [IO.Directory]::Move($icu, $icuTarget)
    $created.Add($icuTarget)
    [IO.Directory]::Move($cs, $locTargetDir)
    $created.Add($locTargetDir)
    [IO.File]::Move($pak, $pakTarget)
    $created.Add($pakTarget)
}
catch {
    for ($i = $created.Count - 1; $i -ge 0; $i--) {
        $path = $created[$i]
        if ($path -eq $pakTarget) {
            [IO.File]::Move($path, (Join-Path $stage 'rollback.pak'))
        } else {
            [IO.Directory]::Move($path, (Join-Path $stage ([IO.Path]::GetFileName($path))))
        }
    }
    throw
}
finally {
    if (Test-Path -LiteralPath $stage -PathType Container) {
        $resolvedStage = (Get-Item -LiteralPath $stage).FullName
        if ($resolvedStage -eq $stage -and [IO.Path]::GetDirectoryName($resolvedStage) -eq $gameContent) {
            Remove-Item -LiteralPath $resolvedStage -Recurse
        }
    }
}
Write-Output 'Čeština je nainstalovaná. Ve hře otevřete Nastavení > Jazyk, vyberte Čeština a stiskněte Použít.'
