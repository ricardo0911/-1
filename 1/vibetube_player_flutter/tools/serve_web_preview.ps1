param(
    [int]$Port = 5180
)

$ErrorActionPreference = "Stop"

[Console]::InputEncoding = [Text.UTF8Encoding]::new($false)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$BuildRoot = Join-Path $ProjectRoot "build\web"
$PythonExe = Join-Path $env:LOCALAPPDATA "Programs\Python\Python314\python.exe"

if (-not (Test-Path $BuildRoot)) {
    throw "Web build not found at $BuildRoot"
}

if (-not (Test-Path $PythonExe)) {
    throw "python.exe not found at $PythonExe"
}

Push-Location $BuildRoot
try {
    & $PythonExe -m http.server $Port --bind 127.0.0.1
}
finally {
    Pop-Location
}
