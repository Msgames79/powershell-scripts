if ($PSVersionTable.PSVersion.Major -ge 6) {
    Write-Error -Message "Run this script ${PSCommandPath} on Windows PowerShell to use this"
    exit
}

# Register Add-PathVariable, Remove-PathVariable and Format-PathVariable
if (Test-Path "${PSScriptRoot}\patheditor.ps1") {
    . "${PSScriptRoot}\patheditor.ps1"
}
else {
    Invoke-RestMethod -Uri "https://raw.githubusercontent.com/Msgames79/powershell-scripts/refs/heads/main/patheditor.ps1" | Invoke-Expression
}

function Stop-AllPwsh {
    if (-not ([Security.Principal.WindowsPrincipal]([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Error -Message "Run Stop-AllPwsh as an administrator"
        return
    }
    Get-Process -Name "pwsh" | Stop-Process -Force
}

function Install-Pwsh {
    [CmdletBinding()]
    param ()
    try {
        [System.Console]::TreatControlCAsInput = $true

        if ([bool](Get-Command -Name "pwsh" -ErrorAction SilentlyContinue)) {
            Write-Error -Message "pwsh is already installed"
            return
        }

        if (-not ([Security.Principal.WindowsPrincipal]([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            Write-Error -Message "Run Install-Pwsh as an administrator to install pwsh"
            return
        }

        if (($ENV:PATH -split ";") -notcontains "C:\Program Files\PowerShell\7") {
            Write-Host -Object "Setting up Path..."
            Add-PathVariable -Path "C:\Program Files\PowerShell\7" -Target Machine
            Write-Host -Object "Path set successfully."
        }

        if ([bool](Get-Command -Name "pwsh" -ErrorAction SilentlyContinue)) {
            Write-Error -Message "pwsh is already installed"
            return
        }

        $null = New-Item -Path "C:\Program Files\PowerShell\7" -ItemType Directory -Force
        Get-Childitem -Path "C:\Program Files\PowerShell\7\*" -Recurse | Remove-Item -Recurse -Force
        $ProgressPreference = "SilentlyContinue"
        $latestJson = Invoke-RestMethod -Uri "https://api.github.com/repos/PowerShell/PowerShell/releases/latest"
        Write-Host -Object "Downloading pwsh_$($latestJson.tag_name.TrimStart("v")).zip ($($latestJson.tag_name))"
        Invoke-RestMethod -Uri "https://github.com/PowerShell/PowerShell/releases/latest/download/PowerShell-$($latestJson.tag_name.TrimStart("v"))-win-x64.zip" -OutFile "C:\Program Files\PowerShell\7\pwsh_$($latestJson.tag_name.TrimStart("v")).zip"
        Expand-Archive -Path "C:\Program Files\PowerShell\7\pwsh_$($latestJson.tag_name.TrimStart("v")).zip" -DestinationPath "C:\Program Files\PowerShell\7" -Force
        Remove-Item -Path "C:\Program Files\PowerShell\7\pwsh_$($latestJson.tag_name.TrimStart("v")).zip" -Force
        Get-ChildItem -Path "C:\Program Files\PowerShell\7" -Recurse | Unblock-File
        Write-Host -Object "Installed successfully."
    }
    finally {
        $ProgressPreference = "Continue"
        [System.Console]::TreatControlCAsInput = $false
    }
}
function Update-Pwsh {
    [CmdletBinding()]
    param (
        [switch]
        $removeProfile,
        [switch]
        $removeConfigJson
    )
    try {
        [System.Console]::TreatControlCAsInput = $true

        if (-not ([Security.Principal.WindowsPrincipal]([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            Write-Error -Message "Run Update-Pwsh as an administrator to install pwsh"
            return
        }

        if (-not (Test-Path 'C:\Program Files\PowerShell\7\pwsh.exe') -or -not (Get-Command -Name "pwsh" -ErrorAction SilentlyContinue)) {
            Write-Error -Message "pwsh is not installed. Run Install-Pwsh first."
        }

        if (($ENV:PATH -split ";") -notcontains "C:\Program Files\PowerShell\7") {
            Write-Host -Object "Setting up Path..."
            Add-PathVariable -Path "C:\Program Files\PowerShell\7" -Target Machine
            Write-Host -Object "Path set successfully."
        }

        $ProgressPreference = "SilentlyContinue"
        $latestJson = Invoke-RestMethod -Uri "https://api.github.com/repos/PowerShell/PowerShell/releases/latest"
        if ($latestJson.tag_name.TrimStart("v") -eq (pwsh -NoProfile -Command "`$PSVersionTable.PSVersion.ToString()")) {
            Write-Host -Object "Nothing changed; pwsh is up to date ($($latestJson.tag_name))."
            return
        }
        if (-not $removeProfile -and (Test-Path 'C:\Program Files\PowerShell\7\profile.ps1')) {
            $profiletext = Get-Content -Path "C:\Program Files\PowerShell\7\profile.ps1" -Raw
        }
        else {
            $profiletext = ""
        }
        if (-not $removeConfigJson -and (Test-Path 'C:\Program Files\PowerShell\7\powershell.config.json')) {
            $configJson = Get-Content -Path "C:\Program Files\PowerShell\7\powershell.config.json" -Raw
        }
        else {
            $configJson = ""
        }
        while (Get-Process -Name "pwsh" -ErrorAction SilentlyContinue) {
            Write-Host "$(@(Get-Process -Name "pwsh" -ErrorAction SilentlyContinue).Length) pwshs are still running"
            Start-Sleep -Seconds 1
        }
        if ($removeProfile) {
            Remove-Item -Path "C:\Program Files\PowerShell\7\profile.ps1" -Force -ErrorAction SilentlyContinue
        }
        if ($removeConfigJson) {
            Remove-Item -Path "C:\Program Files\PowerShell\7\powershell.config.json" -Force -ErrorAction SilentlyContinue
        }
        Get-ChildItem "C:\Program Files\PowerShell\7" -Recurse | Where-Object { $_.FullName -notmatch "C:\\Program Files\\PowerShell\\7\\(profile.ps1|powershell.config.json)" } | Remove-Item -Recurse -Force
        $ProgressPreference = "SilentlyContinue"
        Invoke-RestMethod -Uri "https://github.com/PowerShell/PowerShell/releases/latest/download/PowerShell-$($latestJson.tag_name.TrimStart("v"))-win-x64.zip" -OutFile "C:\Program Files\PowerShell\7\pwsh_$($latestJson.tag_name.TrimStart("v")).zip"
        Expand-Archive -Path "C:\Program Files\PowerShell\7\pwsh_$($latestJson.tag_name.TrimStart("v")).zip" -DestinationPath "C:\Program Files\PowerShell\7" -Force
        Remove-Item -Path "C:\Program Files\PowerShell\7\pwsh_$($latestJson.tag_name.TrimStart("v")).zip" -Force
        if ($profiletext) {
            if (-not (Test-Path 'C:\Program Files\PowerShell\7\profile.ps1')) {
                New-Item -Path "C:\Program Files\PowerShell\7\profile.ps1" -ItemType File -Force
            }
            Set-Content -Path "C:\Program Files\PowerShell\7\profile.ps1" -Value $profiletext -Force
        }
        if ($configJson) {
            Set-Content -Path "C:\Program Files\PowerShell\7\powershell.config.json" -Value $configJson -Force
        }
        Get-ChildItem -Path "C:\Program Files\PowerShell\7" -Recurse | Unblock-File
        Write-Host -Object "Updated successfully."
    }
    finally {
        $ProgressPreference = "Continue"
        [System.Console]::TreatControlCAsInput = $false
    }
}

function Uninstall-Pwsh {
    [CmdletBinding()]
    param (
        [switch]
        $keepProfile,
        [switch]
        $keepConfigJson
    )
    try {
        [System.Console]::TreatControlCAsInput = $true

        if (-not ([Security.Principal.WindowsPrincipal]([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            Write-Error -Message "Run Uninstall-Pwsh as an administrator to uninstall pwsh"
            return
        }

        if (-not (Test-Path 'C:\Program Files\PowerShell\7\pwsh.exe')) {
            Write-Error -Message "pwsh is not installed. Run Install-Pwsh first."
            return
        }

        while (Get-Process -Name "pwsh" -ErrorAction SilentlyContinue) {
            Write-Host "$(@(Get-Process -Name "pwsh" -ErrorAction SilentlyContinue).Length) pwshs are still running"
            Start-Sleep -Seconds 1
        }
        if (-not $keepProfile) {
            Remove-Item -Path "C:\Program Files\PowerShell\7\profile.ps1" -Force -ErrorAction SilentlyContinue
        }
        if (-not $keepConfigJson) {
            Remove-Item -Path "C:\Program Files\PowerShell\7\powershell.config.json" -Force -ErrorAction SilentlyContinue
        }
        Get-ChildItem "C:\Program Files\PowerShell\7" -Recurse | Where-Object { $_.FullName -notmatch "C:\\Program Files\\PowerShell\\7\\(profile.ps1|powershell.config.json)" } | Remove-Item -Recurse -Force
        Remove-PathVariable -Path "C:\Program Files\PowerShell\7" -Target Machine
        Write-Host -Object "Uninstalled successfully."
    }
    finally {
        [System.Console]::TreatControlCAsInput = $false
    }
}