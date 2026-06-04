param(
    [string]$NdkVersion = "28.2.13676358"
)

$ErrorActionPreference = "Stop"

[Console]::InputEncoding = [Text.UTF8Encoding]::new($false)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$RustRoot = Join-Path $ProjectRoot "rust"
$AndroidRoot = Join-Path $ProjectRoot "android\app\src\main\jniLibs"
$NdkRoot = Join-Path $env:LOCALAPPDATA "Android\Sdk\ndk\$NdkVersion"
$ToolchainBin = Join-Path $NdkRoot "toolchains\llvm\prebuilt\windows-x86_64\bin"
$CargoExe = Join-Path $env:USERPROFILE ".cargo\bin\cargo.exe"

if (-not (Test-Path $ToolchainBin)) {
    throw "Android NDK not found at $ToolchainBin"
}

if (-not (Test-Path $CargoExe)) {
    throw "cargo.exe not found at $CargoExe"
}

$targets = @(
    @{ Rust = "aarch64-linux-android"; Abi = "arm64-v8a"; Linker = "aarch64-linux-android21-clang.cmd" },
    @{ Rust = "armv7-linux-androideabi"; Abi = "armeabi-v7a"; Linker = "armv7a-linux-androideabi21-clang.cmd" },
    @{ Rust = "x86_64-linux-android"; Abi = "x86_64"; Linker = "x86_64-linux-android21-clang.cmd" },
    @{ Rust = "i686-linux-android"; Abi = "x86"; Linker = "i686-linux-android21-clang.cmd" }
)

foreach ($target in $targets) {
    $linkerPath = Join-Path $ToolchainBin $target.Linker
    if (-not (Test-Path $linkerPath)) {
        throw "Missing linker: $linkerPath"
    }

    $envName = "CARGO_TARGET_{0}_LINKER" -f ($target.Rust.ToUpperInvariant().Replace("-", "_"))
    Set-Item -Path "Env:$envName" -Value $linkerPath

    & $CargoExe build --manifest-path (Join-Path $RustRoot "Cargo.toml") --target $target.Rust --release

    $abiDir = Join-Path $AndroidRoot $target.Abi
    New-Item -ItemType Directory -Force -Path $abiDir | Out-Null

    $sourceLib = Join-Path $RustRoot "target\$($target.Rust)\release\libplayer_rules.so"
    $targetLib = Join-Path $abiDir "libplayer_rules.so"

    Copy-Item -LiteralPath $sourceLib -Destination $targetLib -Force
}

Write-Host "Rust Android libraries copied to $AndroidRoot"
