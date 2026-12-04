<# :
@echo off
powershell -NoProfile -ExecutionPolicy Bypass -Command "Invoke-Expression ([System.IO.File]::ReadAllText('%~f0'))"
exit /b
#>

function Exit-Error {
	param (
        [string]$error = "failed"
    )
	Write-Host "Error:$error"  -ForegroundColor Red
    Read-Host -Prompt "Press enter to exit"
	exit 1
}



Write-Host "Setting up RPi config for Glassout viewer" -ForegroundColor Green

#Check config.txt, cmdline.txt, user-data exist
if (!((Test-Path -Path "config.txt" -PathType Leaf) -and (Test-Path -Path "cmdline.txt" -PathType Leaf) -and (Test-Path -Path "user-data" -PathType Leaf ))) {
	Exit-Error -error "Pi files missing, Have you put this script on the SD card?"
}
#Check user-data-template exits
if (!(Test-Path -Path "user-data-template" -PathType Leaf)) {
	Exit-Error -error "user-data-template missing, Have you put that file on the SD card too?"
}

#This section is display type specific ---

# Append video mode to config.txt
Add-Content -Path "cmdline.txt" -Value " video=DPI-1:640x480@60,reflect_x" -NoNewline

# Append composite to DRM driver line + enable_tvout=1
(Get-Content -Path "config.txt" -Raw) -replace "dtoverlay=vc4-kms-v3d", "dtoverlay=vc4-kms-v3d`ndtoverlay=vc4-kms-dpi-generic`ndtparam=hactive=640,hfp=10,hsync=20,hbp=30`ndtparam=vactive=480,vfp=3,vsync=5,vbp=12`ndtparam=clock-frequency=21000000`ndtparam=hsync-invert=1,vsync-invert=1`nenable_tvout=1`n" | Set-Content -Path "config.txt" -NoNewline

# ---


#replace user-config with template, grabbing the user/timezone/keymap section, extract username and fill in with template
$template = (Get-Content -Path "user-data-template" -Raw)
$original = (Get-Content -Path "user-data" -Raw)
if (!($original -match 'name: "[a-z0-9.-_]+"' )) { Exit-Error -error "Error : Username not found"}
$username = ($Matches[0] -split '"')[1]
Write-Host "Username : $username"

$section = $original -match "time[\s\S]+sudo: null"

$modified = $template -replace "time[\s\S]+sudo: null", $Matches[0]
$modified = $modified -replace '\$username', $username

$modified | Set-Content -Path "user-data" -NoNewline



Read-Host -Prompt "Configuration complete, press enter to exit"
exit 1