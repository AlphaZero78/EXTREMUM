# Earth surface observations for the orbital shot only. No data leaves the project.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$dir = [IO.Directory]::CreateDirectory((Join-Path $root '.work/optics'))
$maps = @{
    'https://assets.science.nasa.gov/content/dam/science/esd/eo/images/bmng/bmng-base/january/world.200401.3x5400x2700.jpg' = '99F5FAAD74EFE985FBF1714C8BE7296CA9999759A1215B65F99B7F1DF278DDE5'
    'https://assets.science.nasa.gov/content/dam/science/esd/eo/images/imagerecords/144000/144897/BlackMarble_2016_01deg_gray.jpg' = '4D2158F59123DADF0696A1CF8909C45018A1DE8D0DAAB40DA04122A5AA7F27C6'
}
foreach ($uri in $maps.Keys) {
    $out = Join-Path $dir.FullName ([IO.Path]::GetFileName($uri))
    if (-not (Test-Path -LiteralPath $out)) {Invoke-WebRequest -Uri $uri -OutFile $out -TimeoutSec 90}
    if ((Get-FileHash -LiteralPath $out).Hash -ne $maps[$uri]) {throw "Unexpected source hash for $uri"}
}
