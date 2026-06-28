$ErrorActionPreference = "Stop"

$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
$Raw = Join-Path $Root "public\assets\raw"
New-Item -ItemType Directory -Force -Path $Raw | Out-Null

function Fetch-Zip {
  param(
    [Parameter(Mandatory=$true)][string]$Name,
    [Parameter(Mandatory=$true)][string]$Url
  )

  $Zip = Join-Path $Raw "$Name.zip"
  $Dir = Join-Path $Raw $Name

  Write-Host "Downloading $Name"
  Invoke-WebRequest -Uri $Url -OutFile $Zip

  if (Test-Path $Dir) {
    Remove-Item -Recurse -Force $Dir
  }
  New-Item -ItemType Directory -Force -Path $Dir | Out-Null
  Expand-Archive -Path $Zip -DestinationPath $Dir -Force
  Write-Host "Extracted to $Dir"
}

Fetch-Zip -Name "kenney_tiny_dungeon" -Url "https://kenney.nl/media/pages/assets/tiny-dungeon/f8422efb44-1674742415/kenney_tiny-dungeon.zip"
Fetch-Zip -Name "kenney_particle_pack" -Url "https://www.kenney.nl/media/pages/assets/particle-pack/f8fe0f8cb8-1677578741/kenney_particle-pack.zip"
Fetch-Zip -Name "game_icons_svg" -Url "https://game-icons.net/archives/ffffff/transparent/game-icons.net.svg.zip"

Write-Host "Done. Review asset-map.tsv and copy selected files into public/assets/<category>."
