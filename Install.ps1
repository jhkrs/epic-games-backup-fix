# Require Administrator privileges
if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Warning "Please right-click this script and select 'Run with PowerShell' (Requires Administrator)."
    Start-Sleep -Seconds 5
    exit
}

Write-Host "====================================================="
Write-Host "   Epic Games Manifest Auto-Backup Installer"
Write-Host "====================================================="
Write-Host ""

# 1. Get User's Drive Letter
$driveInput = Read-Host "Enter the letter of your external hard drive (e.g., D, E, F)"
$drive = $driveInput.Trim(":\") + ":"
$backupFolder = "$drive\EpicGames_Manifest_Backups"

Write-Host "`nTarget Backup Location: $backupFolder"

# 2. Create the hidden installation directory on C:
$installDir = "C:\ProgramData\EpicManifestTools"
if (!(Test-Path $installDir)) {
    New-Item -ItemType Directory -Force -Path $installDir | Out-Null
}

# 3. Generate the Watcher Script (Background task)
$watcherCode = @"
`$source = "C:\ProgramData\Epic\EpicGamesLauncher\Data\Manifests"
`$destination = "$backupFolder"
`$driveLetter = "$drive"

`$watcher = New-Object System.IO.FileSystemWatcher
`$watcher.Path = `$source
`$watcher.Filter = "*.item"
`$watcher.IncludeSubdirectories = `$false
`$watcher.EnableRaisingEvents = `$true

`$action = {
    if (Test-Path `$driveLetter) {
        if (!(Test-Path `$destination)) { New-Item -ItemType Directory -Force -Path `$destination | Out-Null }
        `$path = `$Event.SourceEventArgs.FullPath
        `$name = `$Event.SourceEventArgs.Name
        Copy-Item -Path `$path -Destination "`$destination\`$name" -Force
    }
}

Register-ObjectEvent `$watcher "Created" -Action `$action | Out-Null
Register-ObjectEvent `$watcher "Changed" -Action `$action | Out-Null

while (`$true) { Start-Sleep -Seconds 10 }
"@
Set-Content -Path "$installDir\EpicWatcher.ps1" -Value $watcherCode

# 4. Generate the Restore Script (Desktop Shortcut)
$restoreCode = @"
@echo off
echo Closing Epic Games Launcher...
taskkill /F /IM EpicGamesLauncher.exe >nul 2>&1
timeout /t 2 /nobreak >nul

echo Restoring Epic Games Manifests from $backupFolder...
set SOURCE="$backupFolder"
set DEST="C:\ProgramData\Epic\EpicGamesLauncher\Data\Manifests"

if not exist %SOURCE% (
    echo ERROR: Cannot find backup folder. Is your drive (%drive%) plugged in?
    pause
    exit
)

copy %SOURCE%\*.item %DEST% /Y
echo.
echo Restore Complete! Launching Epic Games...
start "" "C:\Program Files (x86)\Epic Games\Launcher\Portal\Binaries\Win32\EpicGamesLauncher.exe"
"@
Set-Content -Path "$installDir\RestoreEpic.bat" -Value $restoreCode

# 5. Create Desktop Shortcut for the Restore tool
$desktopPath = [Environment]::GetFolderPath('Desktop')
Write-Host "Creating shortcut on Desktop: $desktopPath"
$WshShell = New-Object -comObject WScript.Shell
$Shortcut = $WshShell.CreateShortcut("$desktopPath\Restore Epic Games.lnk")
$Shortcut.TargetPath = "$installDir\RestoreEpic.bat"
$Shortcut.IconLocation = "C:\Program Files (x86)\Epic Games\Launcher\Portal\Binaries\Win32\EpicGamesLauncher.exe,0"
$Shortcut.Save()
Write-Host "Desktop shortcut created successfully!"

# 6. Create the Scheduled Task
Write-Host "Setting up background task..."
$taskName = "EpicGamesManifestBackup"
Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction SilentlyContinue

$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-WindowStyle Hidden -ExecutionPolicy Bypass -File `"$installDir\EpicWatcher.ps1`""
$trigger = New-ScheduledTaskTrigger -AtLogOn
# Run as SYSTEM to keep it totally invisible
$principal = New-ScheduledTaskPrincipal -UserId "NT AUTHORITY\SYSTEM" -LogonType ServiceAccount -RunLevel Highest

Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Principal $principal -Force | Out-Null

# 7. Start the task immediately so they don't have to reboot
Start-ScheduledTask -TaskName $taskName

Write-Host "`n====================================================="
Write-Host "INSTALLATION COMPLETE!"
Write-Host "====================================================="
Write-Host "1. Backups will now happen automatically in the background."
Write-Host "2. A 'Restore Epic Games' shortcut has been placed on your Desktop."
Write-Host "   Use it if Epic ever forgets your games."
Write-Host "`nYou can now close this window."
Start-Sleep -Seconds 10