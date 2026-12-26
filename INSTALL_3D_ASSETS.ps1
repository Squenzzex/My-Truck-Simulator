$ErrorActionPreference = "Stop"
$assets = Join-Path $PSScriptRoot "ROADLIFE\assets\vehicles"
New-Item -ItemType Directory -Force -Path $assets | Out-Null
$models = @(
    @{ Name = "truck.glb"; Url = "https://cdn.3dassets.dev/assets/13944/v1/model.glb" },
    @{ Name = "trailer.glb"; Url = "https://cdn.3dassets.dev/assets/13950/v1/model.glb" },
    @{ Name = "sedan.glb"; Url = "https://cdn.3dassets.dev/assets/18684/v1/model.glb" }
)
foreach ($model in $models) {
    $target = Join-Path $assets $model.Name
    Write-Host "Downloading $($model.Name)..."
    Invoke-WebRequest -Uri $model.Url -OutFile $target
    $bytes = [System.IO.File]::ReadAllBytes($target)
    if ($bytes.Length -lt 12 -or [System.Text.Encoding]::ASCII.GetString($bytes, 0, 4) -ne "glTF") {
        Remove-Item $target -Force -ErrorAction SilentlyContinue
        throw "Downloaded file $($model.Name) is not a valid GLB."
    }
    Write-Host "OK: $($model.Name) ($([math]::Round($bytes.Length / 1KB)) KB)"
}
Write-Host ""
Write-Host "All three CC0 vehicle models are installed."
Write-Host "Close and reopen Godot so it imports the GLB files."
