# API local sin Docker (InMemory). No imprime secretos.
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$dotnet = Join-Path $env:LOCALAPPDATA "dotnet-sdk10\dotnet.exe"
if (-not (Test-Path $dotnet)) { $dotnet = "dotnet" }

$env:PATH = "$(Split-Path $dotnet);$env:PATH"
$env:Database__Provider = "InMemory"
$env:Storage__Provider = "local"
$env:CLOUD = "local"
$env:REGION = "local"
$env:ASPNETCORE_URLS = "http://localhost:8080"

Write-Host "GET http://localhost:8080/info  (Ctrl+C para detener)"
& $dotnet run --project "src\Asistencia.Api" --no-launch-profile
