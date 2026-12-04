<# :
@echo off
powershell -NoProfile -ExecutionPolicy Bypass -Command "Invoke-Expression ([System.IO.File]::ReadAllText('%~f0'))"
exit /b
#>


Write-Host "Setting up RPi config for Glassout viewer" -ForegroundColor Green

# Append tvout to config.txt
Add-Content -Path "cmdline.txt" -Value " video=Composite-1:720x480@60ie,tv_mode=NTSC" -NoNewline

# Append composite to DRM driver line + enable_tvout=1
(Get-Content -Path "config.txt" -Raw) -replace "dtoverlay=vc4-kms-v3d", "dtoverlay=vc4-kms-v3d,composite`nenable_tvout=1`n" | Set-Content -Path "config.txt" -NoNewline

#replace user-config with template, grabbing only user/timezone/keymap
$template = (Get-Content -Path "user-data-template" -Raw)
$original = (Get-Content -Path "user-data" -Raw)

$section = $original -match "time[\s\S]+sudo: null"
#$Matches[0]  | Set-Content -Path "section" -NoNewline

$modified = $template -replace "time[\s\S]+sudo: null", $Matches[0]
$modified | Set-Content -Path "user-data" -NoNewline

Read-Host -Prompt "Configuration complete, press enter to exit"
