# Build the kiramc NeoForge 1.21.1 mod (official Mojang names, no reobf).
#   .\build_neoforge.ps1
#   .\build_neoforge.ps1 -Install -ModsDir "D:\mc1\.minecraft\versions\Mechanomania-航空学\mods"
# Sources are staged into %TEMP% (ASCII path) so javac's argfile encoding never bites.

param(
    [string]$McVersion = "1.21.1",
    [switch]$Install,
    [string]$ModsDir = ""
)

$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$libs = "D:\mc1\.minecraft\libraries"

$clientDirs = Get-ChildItem -LiteralPath (Join-Path $libs "net\minecraft\client") -Directory |
    Where-Object { $_.Name -like "$McVersion-*" } | Sort-Object Name -Descending
$vanilla = $null
foreach ($dir in $clientDirs) {
    $candidate = Get-ChildItem -LiteralPath $dir.FullName -Filter "*-srg.jar" | Select-Object -First 1
    if ($candidate) { $vanilla = $candidate.FullName; break }
}
if (-not $vanilla) { throw "找不到 $McVersion 的 client-*-srg.jar（先启动一次该版本让启动器下载）" }

$neoRoot = Join-Path $libs "net\neoforged\neoforge"
$neoDir = Get-ChildItem -LiteralPath $neoRoot -Directory | Sort-Object Name -Descending | Select-Object -First 1
$neoClient = (Get-ChildItem -LiteralPath $neoDir.FullName -Filter "*-client.jar" | Select-Object -First 1).FullName
$neoUniversal = (Get-ChildItem -LiteralPath $neoDir.FullName -Filter "*-universal.jar" | Select-Object -First 1).FullName
if (-not $neoClient) { throw "找不到 NeoForge client jar" }

$jars = @($neoClient, $vanilla, $neoUniversal)
$jars += Get-ChildItem -LiteralPath $libs -Recurse -Filter *.jar |
    Where-Object { $_.FullName -notmatch '\\net\\minecraft\\client\\' } |
    Select-Object -ExpandProperty FullName
$classpath = ($jars | Select-Object -Unique) -join ";"

# 舞台目录（ASCII 路径，避免 javac 读不懂中文路径）
$stage = "D:\kiramc_nf_build"
if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
New-Item -ItemType Directory -Force -Path (Join-Path $stage "src") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $stage "res") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $stage "out") | Out-Null
Copy-Item -Path (Join-Path $root "src\common\*") -Destination (Join-Path $stage "src") -Recurse -Force
Copy-Item -Path (Join-Path $root "src\v1_21_1\*") -Destination (Join-Path $stage "src") -Recurse -Force
Copy-Item -Path (Join-Path $root "res\v1_21_1\*") -Destination (Join-Path $stage "res") -Recurse -Force

$sources = Get-ChildItem -LiteralPath (Join-Path $stage "src") -Recurse -Filter *.java |
    ForEach-Object { $_.FullName }
$outDir = Join-Path $stage "out"

$javaHome = "D:\工具\Java21\jdk-21.0.13.1+2"
$javac = Join-Path $javaHome "bin\javac.exe"
$jarTool = Join-Path $javaHome "bin\jar.exe"
if (-not (Test-Path $javac)) { $javac = "javac"; $jarTool = "jar" }

$argsFile = Join-Path $stage "javac.args"
$lines = @("-encoding", "UTF-8", "-nowarn", "-proc:none", "-d", $outDir, "-cp", $classpath)
$lines += $sources
[System.IO.File]::WriteAllLines($argsFile, $lines, (New-Object System.Text.UTF8Encoding($false)))

Write-Host ("classpath jars : " + $jars.Count)
Write-Host ("sources        : " + $sources.Count)
& $javac "@$argsFile"
if ($LASTEXITCODE -ne 0) { throw "javac failed" }

$dist = Join-Path $root "dist"
New-Item -ItemType Directory -Force -Path $dist | Out-Null
$artifact = Join-Path $dist "kiramc-neoforge-$McVersion-1.5.0.jar"
if (Test-Path $artifact) { Remove-Item -Force $artifact }
& $jarTool --create --file $artifact -C $outDir . -C (Join-Path $stage "res\") .
if ($LASTEXITCODE -ne 0) { throw "jar failed" }

$info = Get-Item $artifact
$hash = (Get-FileHash $artifact -Algorithm SHA256).Hash
Write-Host ""
Write-Host ("built : " + $info.FullName)
Write-Host ("size  : " + $info.Length + " bytes")
Write-Host ("sha256: " + $hash)

if ($Install) {
    if (-not $ModsDir) { throw 'pass -ModsDir "<game>\.minecraft\versions\<ver>\mods" for -Install' }
    if (-not (Test-Path $ModsDir)) { New-Item -ItemType Directory -Path $ModsDir -Force | Out-Null }
    $dest = Join-Path $ModsDir $info.Name
    Copy-Item -Path $artifact -Destination $dest -Force
    Write-Host ("installed: " + $dest)
}
