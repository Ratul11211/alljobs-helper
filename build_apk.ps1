$ErrorActionPreference = "Stop"
$sdkUrl = "https://dl.google.com/android/repository/commandlinetools-win-10406996_latest.zip"
$sdkDir = "C:\Android\android-sdk"
$cmdlineToolsDir = "$sdkDir\cmdline-tools\latest"
$zipFile = "$sdkDir\cmdline-tools.zip"

if (-not (Test-Path $sdkDir)) {
    New-Item -ItemType Directory -Force -Path $sdkDir | Out-Null
}

if (-not (Test-Path "$cmdlineToolsDir\bin\sdkmanager.bat")) {
    Write-Host "Downloading Android SDK Command Line Tools..."
    Invoke-WebRequest -Uri $sdkUrl -OutFile $zipFile
    Write-Host "Extracting..."
    Expand-Archive -Path $zipFile -DestinationPath "$sdkDir\cmdline-tools" -Force
    Remove-Item $zipFile
    Rename-Item "$sdkDir\cmdline-tools\cmdline-tools" "$sdkDir\cmdline-tools\latest"
}

$env:ANDROID_HOME = $sdkDir
$env:PATH += ";$cmdlineToolsDir\bin"

Write-Host "Accepting licenses..."
echo y | & "$cmdlineToolsDir\bin\sdkmanager.bat" --licenses | Out-Null

Write-Host "Installing platforms and build tools..."
& "$cmdlineToolsDir\bin\sdkmanager.bat" "platforms;android-34" "build-tools;34.0.0" | Out-Null

Write-Host "Building APK..."
cd "e:\New folder (4)\alljobs-helper"
C:\Users\sarke\flutter\bin\flutter.bat build apk --release
