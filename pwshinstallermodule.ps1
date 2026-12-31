if ($PSVersionTable.PSVersion.Major -ge 6) {
    Write-Error -Message "Run this on Windows PowerShell"
    exit
}


function Install-Pwsh {
    [CmdletBinding()]
    param ()
    try {
        [System.Console]::TreatControlCAsInput = $true

        if (-not ([Security.Principal.WindowsPrincipal]([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            "Run Install-Pwsh as an administrator to install pwsh"
        }

        if (Test-Path -LiteralPath "C:\Program Files\PowerShell\7\pwsh.exe") {
            $response1 = $Host.UI.PromptForChoice(
                "pwsh is already installed but not in your PATH",
                "Do you want to set PATH? (Default: No)",
                [System.Management.Automation.Host.ChoiceDescription[]]@(
                    @("&Yes", "Set PATH and exit"),
                    @("&No", "Do not set PATH and exit"),
                    @("&Reinstall", "Reinstall, set PATH and exit")
                ), 1)
            switch ($response1) {
                0 {
                    Add-PathVariable -Path "C:\Program Files\PowerShell\7" -Target Machine
                    Write-Host -Object "Path set successfully."
                }
                1 {
                    Write-Host -Object "Nothing changed."
                    return
                }
                2 {
    
                }
            }
        }
    }
    finally {
        [System.Console]::TreatControlCAsInput = $false
    }
}