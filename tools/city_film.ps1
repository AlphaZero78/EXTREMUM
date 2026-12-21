# Render the in-engine film into the ignored workspace. Never change the
# player's window settings or send events to the desktop.
param(
    [switch] $Rescue,
    [switch] $Weather,
    [switch] $Town,
    [switch] $Opening,
    [switch] $Field,
    [switch] $Atlas,
    [switch] $Shifts,
    [string] $Godot = '.work\engine\Godot_v4.6.3-stable_win64_console.exe',
    [string] $Encoder = '.work\venv\Lib\site-packages\imageio_ffmpeg\binaries\ffmpeg-win-x86_64-v9.0.2.exe'
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
Push-Location -LiteralPath $root
try {
    $bin = (Resolve-Path -LiteralPath $Godot).Path
    $ffmpeg = (Resolve-Path -LiteralPath $Encoder).Path
    $run = Join-Path $root ('.work\record-' + [guid]::NewGuid().ToString('N'))
    [void](New-Item -ItemType Directory -Path $run)
    $avi = Join-Path $run 'city.avi'
    $mp4 = Join-Path $run 'city.mp4'
    $log = Join-Path $run 'record.txt'
    $err = Join-Path $run 'record.err'
    # Movie Maker reads project dimensions before it applies any
    # command-line resolution. A local override lasts for this run only.
    $local = Join-Path $root 'override.cfg'
    $settings = "[display]`nwindow/size/viewport_width=1920`nwindow/size/viewport_height=1080`nwindow/size/window_width_override=1920`nwindow/size/window_height_override=1080`n"
    $content = [Text.Encoding]::UTF8.GetBytes($settings)
    $file = [IO.File]::Open($local, 'CreateNew', 'Write', 'None')
    try { $file.Write($content, 0, $content.Length) } finally { $file.Dispose() }
    try {
        Write-Output $run
        $arguments = '--path . --position 5900,1900 --resolution 1920x1080 --disable-vsync --fixed-fps 30 --write-movie "' + $avi + '" --script res://tests/first_morning.gd --quit-after 5400'
        if ($Shifts) { $arguments = $arguments.Replace("first_morning.gd", "shift_reel.gd") }
        elseif ($Atlas) { $arguments = $arguments.Replace("first_morning.gd", "atlas_film.gd").Replace("--quit-after 5400","--quit-after 9900") }
        elseif ($Field) { $arguments = $arguments.Replace("first_morning.gd", "valley_reel.gd") }
        elseif ($Opening) { $arguments = $arguments.Replace("first_morning.gd", "first_platform.gd").Replace("--quit-after 5400","--quit-after 9800") }
        elseif ($Town) { $arguments = $arguments.Replace("first_morning.gd", "town_film.gd").Replace("--quit-after 5400","--quit-after 6900") }
        elseif ($Weather) { $arguments = $arguments.Replace("first_morning.gd", "weather_film.gd") }
        elseif ($Rescue) { $arguments += ' -- rescue' }
        $render = Start-Process -WindowStyle Hidden -FilePath $bin -WorkingDirectory $root -ArgumentList $arguments -PassThru -Wait -RedirectStandardOutput $log -RedirectStandardError $err
        Get-Content -LiteralPath $log -Encoding UTF8 | Select-Object -Last 18
        if ($render.ExitCode -ne 0 -or (Get-Item -LiteralPath $err).Length -gt 0) {
            Get-Content -LiteralPath $err -Encoding UTF8 | Select-Object -First 16
            throw 'Review the Godot recording log'
        }
    }
    finally {
        if ([IO.File]::ReadAllText($local) -ceq $settings) {
            Add-Type -AssemblyName Microsoft.VisualBasic
            [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($local, 'OnlyErrorDialogs', 'SendToRecycleBin')
        } else { Write-Warning 'The temporary display override changed during recording. It has been retained.' }
    }
    $report = [IO.File]::ReadAllText($log)
    if ($report -notmatch '1920×1080 @ 30 FPS' -or $report -notmatch 'LIVE .*? (\d+) frames, status \[\]') {
        throw 'Unexpected frame size, duration or event sequence. Review the log before encoding.'
    }
    $frames = [int]$Matches[1]
    $duration = ($frames / 30.0).ToString('0.000',[Globalization.CultureInfo]::InvariantCulture)
    $fade = ($frames / 30.0 - 1.3).ToString('0.000',[Globalization.CultureInfo]::InvariantCulture)
    & $ffmpeg -v error -nostdin -i $avi -t $duration -vf 'scale=in_range=pc:out_range=tv:out_color_matrix=bt709,format=yuv420p' -c:v libx264 -colorspace bt709 -color_primaries bt709 -color_trc bt709 -crf 18 -preset medium -maxrate 18M -bufsize 36M -g 90 -threads 8 -c:a aac -b:a 224k -ar 48000 -af "volume=3.2dB,alimiter=limit=0.95:level=false,afade=t=in:st=0:d=0.42,afade=t=out:st=$($fade):d=1.3" -movflags +faststart $mp4
    if ($LASTEXITCODE -ne 0) { throw 'Movie encoding failed' }
    Get-Item -LiteralPath $mp4 | Select-Object FullName,Length
}
finally { Pop-Location }
