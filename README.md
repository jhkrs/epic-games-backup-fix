# Epic Games Manifest Auto-Backup

Automatically backs up your Epic Games Launcher manifest files to an external drive — so if Epic ever "forgets" your installed games, you can restore them in seconds without re-downloading anything.

## The Problem

Epic Games Launcher stores records of your installed games as `.item` files in:

```
C:\ProgramData\Epic\EpicGamesLauncher\Data\Manifests
```

If these files get corrupted or deleted, the launcher loses track of your games and wants to download them again. This tool keeps a live backup of those files on your external drive.

## What It Does

- **Auto-backup:** Runs silently in the background at system startup. Any time a manifest file is created or changed, it's instantly copied to your external drive.
- **Easy restore:** Places a "Restore Epic Games" shortcut on your Desktop. One double-click restores all your manifest files and relaunches the launcher.

## Requirements

- Windows
- An external hard drive (USB, SSD, etc.)
- PowerShell (built into Windows)
- Administrator privileges to install

## Installation

1. Plug in your external hard drive.
2. Right-click `Install.ps1` and select **"Run with PowerShell"**.
   - If prompted, confirm you want to run as Administrator.
3. Enter the drive letter of your external drive when prompted (e.g., `D`, `E`, `F`).
4. That's it. Installation takes a few seconds.

> **Note:** If PowerShell blocks the script, open PowerShell as Administrator and run:
> ```
> Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
> ```
> Then re-run the installer.

## Restoring Your Games

If Epic Games forgets your installed games:

1. Make sure your external drive is plugged in.
2. Double-click the **"Restore Epic Games"** shortcut on your Desktop.
3. Wait a moment — it will close the launcher, copy your manifest files back, and relaunch Epic.

## What Gets Installed

| Item | Location |
|------|----------|
| Background watcher script | `C:\ProgramData\EpicManifestTools\EpicWatcher.ps1` |
| Restore batch script | `C:\ProgramData\EpicManifestTools\RestoreEpic.bat` |
| Desktop shortcut | `%USERPROFILE%\Desktop\Restore Epic Games.lnk` |
| Scheduled task | `EpicGamesManifestBackup` (runs at logon as SYSTEM) |
| Backup folder | `<YourDrive>:\EpicGames_Manifest_Backups\` |

## Uninstalling

To remove everything:

1. Open **Task Scheduler** and delete the task named `EpicGamesManifestBackup`.
2. Delete the folder `C:\ProgramData\EpicManifestTools`.
3. Delete the "Restore Epic Games" shortcut from your Desktop.
4. Optionally delete the backup folder from your external drive.

## License

MIT — see [LICENSE](LICENSE).
