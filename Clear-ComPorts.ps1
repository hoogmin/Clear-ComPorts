<# 
==============================================================
 Clear-ComPorts.ps1
 A utility to:
   - Show reserved COM ports
   - Clear all COM port reservations
   - Remove ghosted COM devices
   - Perform both steps together

 Run as Administrator.
 Author: Javier Martinez
 License: MIT

 ENCODING NOTE: UTF-8 with BOM required for this file or PS 5.1 will behave badly with special chars.
==============================================================
#>

#Requires -RunAsAdministrator

function Get-ReservedComPorts {
    $regPath = "HKLM:\SYSTEM\CurrentControlSet\Control\COM Name Arbiter"
    $reserved = Get-ItemProperty -Path $regPath -Name "ComDB" -ErrorAction "SilentlyContinue"

    if (-not $reserved) {
        Write-Host "ERROR: Could not read COM Name Arbiter registry key." -ForegroundColor "Red"
        return
    }

    # We can tell which COM ports are reserved by checking the bits in the ComDB byte array (bitmap)
    $bytes = $reserved.ComDB
    $portsInUse = @()

    for ($i = 0; $i -lt 256; $i++) {
        $byteIndex = [math]::Floor($i / 8)
        $bitIndex  = $i % 8

        # Bitwise AND to check if the bit is set with a mask
        if ($bytes[$byteIndex] -band (1 -shl $bitIndex)) {
            $portsInUse += "COM$($i+1)"
        }
    }

    return $portsInUse
}

function Clear-ReservedComPorts {
    Write-Host "`nClearing COM port reservations..." -ForegroundColor "Cyan"

    $regPath = "HKLM:\SYSTEM\CurrentControlSet\Control\COM Name Arbiter"
    $newBytes = New-Object byte[] 32

    Set-ItemProperty -Path $regPath -Name "ComDB" -Value $newBytes | Out-Null
    Write-Host "✔ COM port reservations cleared." -ForegroundColor "Green"
}

function Remove-GhostComDevices {
    Write-Host "`nRemoving ghosted COM devices..." -ForegroundColor "Cyan"
    # Get all "Ports" devices and filter ghosted ones
    $ghostIds = pnputil /enum-devices /class Ports | Select-String "Instance ID:" |
        ForEach-Object {
            $id = ($_ -split ":\s+",2)[1]
            $id
        }

    if (-not $ghostIds) {
        Write-Host "No ghosted COM devices found."
        return
    }

    foreach ($id in $ghostIds) {
        Write-Host "Removing $id..."
        pnputil /remove-device "$id" /force | Out-Null
    }

    Write-Host "✔ Ghosted COM devices removed." -ForegroundColor "Green"
}

function Show-Menu {
    Clear-Host
    Write-Host "====================================================" -ForegroundColor "Yellow"
    Write-Host "     Javi's COM Port Maintenance Utility"
    Write-Host "====================================================" -ForegroundColor "Yellow"
    Write-Host "1. Show reserved COM ports"
    Write-Host "2. Clear reserved COM ports"
    Write-Host "3. Remove ghosted COM devices"
    Write-Host "4. Clear reserved COM ports + remove ghosted devices"
    Write-Host "5. Exit"
}

do {
    Show-Menu
    $choice = Read-Host "`nSelect an option (1-5)"

    switch ($choice) {
        "1" {
            Write-Host "`nReserved COM Ports:" -ForegroundColor "Cyan"
            $ports = Get-ReservedComPorts
            if ($ports.Count -eq 0) {
                Write-Host "(None reserved)"
            } else {
                $ports | ForEach-Object { Write-Host "  $_" }
            }
            Pause
        }

        "2" {
            $confirm = Read-Host "Clear ALL reserved COM ports? (Y/N)"
            if ($confirm -match "^[Yy]$") {
                Clear-ReservedComPorts
            } else {
                Write-Host "Canceled."
            }
            Pause
        }

        "3" {
            $confirm = Read-Host "Remove ghosted COM devices? (Y/N)"
            if ($confirm -match "^[Yy]$") {
                Remove-GhostComDevices
            } else {
                Write-Host "Canceled."
            }
            Pause
        }

        "4" {
            $confirm = Read-Host "Perform full cleanup (reservations + ghost devices)? (Y/N)"
            if ($confirm -match "^[Yy]$") {
                Clear-ReservedComPorts
                Remove-GhostComDevices
            } else {
                Write-Host "Canceled."
            }
            Pause
        }

        "5" {
            Write-Host "Exiting." -ForegroundColor "Green"
        }

        default {
            Write-Host "Invalid selection." -ForegroundColor "Red"
        }
    }
} while ($choice -ne "5")
