param(
    [string]$Sdk = "$env:LOCALAPPDATA\Android\Sdk",
    [string]$BuildTools = "36.0.0",
    [string]$Platform = "android-37.0"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$app = Join-Path $root "app\src\main"
$build = Join-Path $root "build"
$bt = Join-Path $Sdk "build-tools\$BuildTools"
$androidJar = Join-Path $Sdk "platforms\$Platform\android.jar"
$aapt2 = Join-Path $bt "aapt2.exe"
$d8 = Join-Path $bt "d8.bat"
$zipalign = Join-Path $bt "zipalign.exe"
$apksigner = Join-Path $bt "apksigner.bat"

if (!(Test-Path $androidJar)) { throw "android.jar not found at $androidJar" }
if (!(Test-Path $aapt2)) { throw "aapt2 not found at $aapt2" }

# Clean
if (Test-Path $build) { Remove-Item -Recurse -Force $build }
New-Item -ItemType Directory -Force -Path "$build\compiled_res" | Out-Null
New-Item -ItemType Directory -Force -Path "$build\gen" | Out-Null
New-Item -ItemType Directory -Force -Path "$build\classes" | Out-Null
New-Item -ItemType Directory -Force -Path "$build\dex" | Out-Null
New-Item -ItemType Directory -Force -Path "$build\out" | Out-Null

Write-Host "==> Compiling resources..."
& $aapt2 compile --dir "$app\res" -o "$build\compiled_res\res.zip"
if ($LASTEXITCODE -ne 0) { throw "aapt2 compile failed" }

Write-Host "==> Linking resources..."
& $aapt2 link `
    -o "$build\out\app-unaligned.apk" `
    -I $androidJar `
    --manifest "$app\AndroidManifest.xml" `
    --java "$build\gen" `
    --auto-add-overlay `
    "$build\compiled_res\res.zip"
if ($LASTEXITCODE -ne 0) { throw "aapt2 link failed" }

Write-Host "==> Compiling Java..."
# Strip UTF-8 BOM from Java sources (PowerShell Set-Content can add it)
Get-ChildItem -Recurse "$app\java" -Filter "*.java" | ForEach-Object {
    $bytes = [System.IO.File]::ReadAllBytes($_.FullName)
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
        $nb = New-Object byte[] ($bytes.Length - 3)
        [Array]::Copy($bytes, 3, $nb, 0, $bytes.Length - 3)
        [System.IO.File]::WriteAllBytes($_.FullName, $nb)
    }
}

$sources = Get-ChildItem -Recurse "$app\java" -Filter "*.java" | ForEach-Object { $_.FullName }
# Also include generated R.java
$genSources = Get-ChildItem -Recurse "$build\gen" -Filter "*.java" | ForEach-Object { $_.FullName }
$allSources = @($sources) + @($genSources)

# Use javac
$javac = Get-Command javac -ErrorAction SilentlyContinue
if (!$javac) {
    # try common locations
    $candidates = @(
        "C:\Program Files\Eclipse Adoptium\jdk-25.0.5.8-hotspot\bin\javac.exe",
        "C:\Program Files\Common Files\Oracle\Java\javapath\javac.exe"
    )
    foreach ($c in $candidates) { if (Test-Path $c) { $javac = $c; break } }
} else {
    $javac = $javac.Source
}
if (!$javac) { throw "javac not found" }

# Compile directly (small project, no response file needed)
$javacArgs = @('--release','8','-classpath',$androidJar,'-d',"$build\classes",'-encoding','UTF-8') + $allSources
& $javac @javacArgs
if ($LASTEXITCODE -ne 0) { throw "javac failed" }

Write-Host "==> Dexing..."
$classFiles = Get-ChildItem -Recurse "$build\classes" -Filter "*.class" | ForEach-Object { $_.FullName }
$d8Args = @('--output', "$build\dex", '--lib', $androidJar) + $classFiles
& $d8 @d8Args
if ($LASTEXITCODE -ne 0) { throw "d8 failed" }

Write-Host "==> Packaging dex into APK..."
# The apk from aapt2 link is a zip; add classes.dex
Copy-Item "$build\out\app-unaligned.apk" "$build\out\app-unaligned2.apk" -Force
Compress-Archive -Path "$build\dex\classes.dex" -DestinationPath "$build\out\classes.zip" -Force
# Use jar/zip to add - easier to use powershell's ability? No, Compress-Archive won't merge.
# Use aapt add? not in build-tools 36. Or use python zipfile. Or use 7z.
# Simpler: use System.IO.Compression via .NET
Add-Type -AssemblyName System.IO.Compression.FileSystem
$apkPath = "$build\out\app-unaligned2.apk"
$dexPath = "$build\dex\classes.dex"
$zip = [System.IO.Compression.ZipFile]::Open($apkPath, [System.IO.Compression.ZipArchiveMode]::Update)
$entry = $zip.GetEntry("classes.dex")
if ($entry) { $entry.Delete() }
[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $dexPath, "classes.dex") | Out-Null
$zip.Dispose()

Write-Host "==> Zipalign..."
$aligned = "$build\out\LLauncher-Retro-unaligned.apk"
if (Test-Path $zipalign) {
    & $zipalign -f -p 4 "$build\out\app-unaligned2.apk" $aligned
    if ($LASTEXITCODE -ne 0) { throw "zipalign failed" }
} else {
    Copy-Item "$build\out\app-unaligned2.apk" $aligned -Force
}

Write-Host "==> Signing..."
# Create debug keystore if needed
$keystore = Join-Path $root "debug.keystore"
if (!(Test-Path $keystore)) {
    $keytool = Get-Command keytool -ErrorAction SilentlyContinue
    if (!$keytool) {
        $candidates = @(
            "C:\Program Files\Eclipse Adoptium\jdk-25.0.5.8-hotspot\bin\keytool.exe",
            "C:\Program Files\Common Files\Oracle\Java\javapath\keytool.exe"
        )
        foreach ($c in $candidates) { if (Test-Path $c) { $keytool = $c; break } }
    } else { $keytool = $keytool.Source }
    if ($keytool) {
        & $keytool -genkeypair -v -keystore $keystore -storepass android -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Android Debug,O=Android,C=US"
    } else {
        Write-Warning "keytool not found, APK will be unsigned"
    }
}

$final = Join-Path $root "LLauncher-Retro.apk"
if ((Test-Path $keystore) -and (Test-Path $apksigner)) {
    & $apksigner sign --ks "$keystore" --ks-pass pass:android --key-pass pass:android --out "$final" "$aligned"
    if ($LASTEXITCODE -ne 0) { throw "apksigner failed" }
} else {
    Copy-Item $aligned $final -Force
    Write-Warning "APK not signed (missing keystore or apksigner). It may not install on some devices."
}

Write-Host ""
Write-Host "=== BUILD SUCCESS ==="
Write-Host "APK: $final"
Get-Item $final | Select-Object Name, Length, LastWriteTime









