# Clear-ComPorts.ps1 Utility

## Easily clear reserved and ghosted COM ports on Windows

![Clear-ComPorts Interface](./interface_scrshot.png)

A small PowerShell utility, compatible with both Windows PowerShell (5.1)
and PowerShell Core. Useful for clearing out reserved or ghosted COM ports
without having to touch or memorize registry keys or uninstall devices manually in device manager. This script will clear everything fast and easy.
Has safe confirmations before modifying the registry and requires admin privileges to run.

No COM ports being available due to system reservations is common on Windows if you test a lot of serial and embedded devices, so this script aims to make solving this issue easier.

### Steps To Run

1. Download the script `Clear-ComPorts.ps1` from this repository.
2. On your local PowerShell Terminal, run `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned`, if not `RemoteSigned` already.
3. Open your console/terminal as *admin* in the directory where you downloaded the script and execute it via `.\Clear-ComPorts.ps1`.

Now the script will be running. It is pretty straightforward from there, just numerical options that you enter based on what you want to do.

### What are reserved and ghosted COM ports?

When connecting serial devices to Windows the OS will assign port numbers (e.g. COM111) to specific devices and thus those numbers cannot be assigned to another device. A ghosted COM port is an entry for a device that was connected but no longer is. Ghosted COM ports are hidden in the Windows device manager. The combination of these two can lead to situations where you try to attach a device but it is no longer recognized not because there is an issue with the device itself but because Windows has exhausted its COM ports. This is the core problem this script aims to relieve.
