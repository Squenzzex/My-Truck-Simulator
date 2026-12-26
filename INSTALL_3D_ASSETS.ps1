$ErrorActionPreference = "Stop"
$projectRoot = Join-Path $PSScriptRoot "ROADLIFE"
$vehicleDir = Join-Path $projectRoot "assets\vehicles"
$worldDir = Join-Path $projectRoot "assets\world"
$natureDir = Join-Path $projectRoot "assets\nature"
New-Item -ItemType Directory -Force -Path $vehicleDir,$worldDir,$natureDir | Out-Null

$files = @(
    @{ Path = "assets\vehicles\european_rig.glb"; Url = "https://tevy.dev/models/team-truck/v1/lod0.glb"; MinBytes = 50000 },
    @{ Path = "assets\world\grass.glb"; Url = "https://raw.githubusercontent.com/kayquer/kit-cidade-lowpoly/main/variants/pbr/terreno/grama.glb"; MinBytes = 1000 },
    @{ Path = "assets\world\road.glb"; Url = "https://raw.githubusercontent.com/kayquer/kit-cidade-lowpoly/main/variants/pbr/ruas/asfalto_reta.glb"; MinBytes = 1000 },
    @{ Path = "assets\world\house_a.glb"; Url = "https://raw.githubusercontent.com/kayquer/kit-cidade-lowpoly/main/variants/pbr/residencial/casa_media.glb"; MinBytes = 1000 },
    @{ Path = "assets\world\house_b.glb"; Url = "https://raw.githubusercontent.com/kayquer/kit-cidade-lowpoly/main/variants/pbr/residencial/casa_simples.glb"; MinBytes = 1000 },
    @{ Path = "assets\world\house_c.glb"; Url = "https://raw.githubusercontent.com/kayquer/kit-cidade-lowpoly/main/variants/pbr/residencial/casa_sobrado.glb"; MinBytes = 1000 },
    @{ Path = "assets\world\warehouse.glb"; Url = "https://raw.githubusercontent.com/kayquer/kit-cidade-lowpoly/main/variants/pbr/industrial/galpao.glb"; MinBytes = 1000 },
    @{ Path = "assets\world\fuel_station.glb"; Url = "https://raw.githubusercontent.com/kayquer/kit-cidade-lowpoly/main/variants/pbr/comercial/posto_combustivel.glb"; MinBytes = 1000 },
    @{ Path = "assets\world\streetlight.glb"; Url = "https://raw.githubusercontent.com/kayquer/kit-cidade-lowpoly/main/variants/pbr/mobiliario/poste_luz.glb"; MinBytes = 1000 },
    @{ Path = "assets\world\stop_sign.glb"; Url = "https://raw.githubusercontent.com/kayquer/kit-cidade-lowpoly/main/variants/pbr/mobiliario/placa_pare.glb"; MinBytes = 1000 },
    @{ Path = "assets\world\trash_bin.glb"; Url = "https://raw.githubusercontent.com/kayquer/kit-cidade-lowpoly/main/variants/pbr/mobiliario/lixeira.glb"; MinBytes = 1000 },
    @{ Path = "assets\world\bus_stop.glb"; Url = "https://raw.githubusercontent.com/kayquer/kit-cidade-lowpoly/main/variants/pbr/mobiliario/ponto_onibus.glb"; MinBytes = 1000 },
    @{ Path = "assets\world\car.glb"; Url = "https://raw.githubusercontent.com/kayquer/kit-cidade-lowpoly/main/variants/pbr/veiculos/carro.glb"; MinBytes = 1000 },
    @{ Path = "assets\nature\pine_tree.glb"; Url = "https://raw.githubusercontent.com/kayquer/nature-countryside-low-poly-3d-models/main/models/pine_tree.glb"; MinBytes = 1000 },
    @{ Path = "assets\nature\broadleaf_tree.glb"; Url = "https://raw.githubusercontent.com/kayquer/nature-countryside-low-poly-3d-models/main/models/broadleaf_tree.glb"; MinBytes = 1000 }
)

foreach ($file in $files) {
    $target = Join-Path $projectRoot $file.Path
    New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
    Write-Host "Downloading $($file.Path)..."
    Invoke-WebRequest -Uri $file.Url -OutFile $target
    $bytes = [System.IO.File]::ReadAllBytes($target)
    if ($bytes.Length -lt $file.MinBytes -or [System.Text.Encoding]::ASCII.GetString($bytes, 0, 4) -ne "glTF") {
        Remove-Item $target -Force -ErrorAction SilentlyContinue
        throw "Invalid GLB download: $($file.Path). No file was installed."
    }
    Write-Host ("  OK - {0:N0} KB" -f ($bytes.Length / 1KB))
}
Write-Host ""
Write-Host "Installed the European cab-over articulated truck and the PBR environment assets."
Write-Host "The truck model includes its matching semitrailer and animated wheel parts."
Write-Host "Now open ROADLIFE/project.godot in Godot and wait for GLB import to finish."
