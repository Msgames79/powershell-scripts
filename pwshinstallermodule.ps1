function Install-Pwsh {
    [CmdletBinding()]
    param (
        [switch]$local = $false
    )
    try {
        [System.Console]::TreatControlCAsInput = $true
    
        if ($null -ne (Get-Command -Name "pwsh")) {
            Write-Host -Object "pwsh is already installed." -ForegroundColor Red
            Read-Host
            return
        }
    
        if (Test-Path -LiteralPath ([System.IO.Path]::Combine($pwshPath, "pwsh.exe"))) {
            $response1 = $Host.UI.PromptForChoice(
                "pwsh is not in your PATH",
                "Do you want to set PATH? (Default: No)",
                [System.Management.Automation.Host.ChoiceDescription[]]@(
                    @("&Yes", "Set PATH and exit"),
                    @("&No", "Do not set PATH and exit"),
                    @("&Reinstall", "Reinstall, set PATH and exit")
                ), 1)
            switch ($response1) {
                0 {

                }
                1 {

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