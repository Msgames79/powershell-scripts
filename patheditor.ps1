if ($PSVersionTable.PSVersion.Major -gt 5 -and -not $IsWindows) {
    throw "Only for Windows"
}
function Add-PathVariable {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [System.Collections.Generic.List[string]]
        $Path,
        [Parameter(Mandatory = $true)]
        [System.EnvironmentVariableTarget]
        $Target
    )
    begin {
        if ($Target -eq 'Machine' -and -not ([Security.Principal.WindowsPrincipal]([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            Write-Error -Message "Run Add-PathVariable as an administrator to add Path variable"
            return
        }
        if (([Security.Principal.WindowsPrincipal]([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            Format-PathVariable
        }
        [string[]]$ValidPathList = @()
    }
    process {
        foreach ($selectedPath in $Path) {
            $selectedPath = $selectedPath.Trim().TrimEnd('\')
            if ($selectedPath -ne "") {
                if ((Split-Path -Path $selectedPath -IsAbsolute) -and (Test-Path -Path $selectedPath -IsValid)) {
                    $ValidPathList += $selectedPath
                    Write-Host -Object "Path to add: ${selectedPath}"
                }
            }
        }
    }
    end {
        [System.Environment]::SetEnvironmentVariable("PATH", (([string[]]@([System.Environment]::GetEnvironmentVariable("PATH", $Target) -split ';' | Where-Object { $_.Length -gt 0 }) + $ValidPathList | ForEach-Object { $_.TrimEnd('\') } | Select-Object -Unique) -join ';'), $Target)
        [System.Environment]::SetEnvironmentVariable("PATH", (([string[]]@([System.Environment]::GetEnvironmentVariable("PATH", [System.EnvironmentVariableTarget]::Process) -split ';' | Where-Object { $_.Length -gt 0 }) + $ValidPathList | ForEach-Object { $_.TrimEnd('\') } | Select-Object -Unique) -join ';'), [System.EnvironmentVariableTarget]::Process)
    }
}
function Remove-PathVariable {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [System.Collections.Generic.List[string]]
        $Path,
        [Parameter(Mandatory = $true)]
        [System.EnvironmentVariableTarget]
        $Target
    )
    begin {
        if ($Target -eq 'Machine' -and -not ([Security.Principal.WindowsPrincipal]([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            Write-Error -Message "Run Remove-PathVariable as an administrator to remove Path variable"
            return
        }
        if (([Security.Principal.WindowsPrincipal]([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            Format-PathVariable
        }
        [string[]]$ValidPathList = @()
    }
    process {
        foreach ($selectedPath in $Path) {
            $selectedPath = $selectedPath.Trim().TrimEnd('\')
            if ($selectedPath -ne "") {
                if ((Split-Path -Path $selectedPath -IsAbsolute) -and (Test-Path -Path $selectedPath -IsValid)) {
                    $ValidPathList += $selectedPath
                    Write-Host -Object "Path to remove: ${selectedPath}"
                }
            }
        }
    }
    end {
        [System.Environment]::SetEnvironmentVariable("PATH", (([string[]]@([System.Environment]::GetEnvironmentVariable("PATH", $Target) -split ';' | Where-Object { $_.Length -gt 0 }) | Where-Object { $_ -notcontains $ValidPathList } | ForEach-Object { $_.TrimEnd('\') } | Select-Object -Unique) -join ';'), $Target)
        [System.Environment]::SetEnvironmentVariable("PATH", (([string[]]@([System.Environment]::GetEnvironmentVariable("PATH", [System.EnvironmentVariableTarget]::Process) -split ';' | Where-Object { $_.Length -gt 0 }) | Where-Object { $_ -notcontains $ValidPathList } | ForEach-Object { $_.TrimEnd('\') } | Select-Object -Unique) -join ';'), [System.EnvironmentVariableTarget]::Process)
    }
}

function Format-PathVariable {
    if (-not ([Security.Principal.WindowsPrincipal]([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Error -Message "Run Format-PathVariable as an administrator to format path variable"
        return
    }
    [System.Environment]::SetEnvironmentVariable("Path", ((([string[]]@([System.Environment]::GetEnvironmentVariable("Path", [System.EnvironmentVariableTarget]::User)) -split ";") | Where-Object { $_.Length -gt 0 -and (Split-Path -Path $_ -IsAbsolute) -and (Test-Path -Path $_ -IsValid) } | ForEach-Object { $_.TrimEnd("\") }) -join ";"), [System.EnvironmentVariableTarget]::User)
    [System.Environment]::SetEnvironmentVariable("Path", ((([string[]]@([System.Environment]::GetEnvironmentVariable("Path", [System.EnvironmentVariableTarget]::Machine)) -split ";") | Where-Object { $_.Length -gt 0 -and (Split-Path -Path $_ -IsAbsolute) -and (Test-Path -Path $_ -IsValid) } | ForEach-Object { $_.TrimEnd("\") }) -join ";"), [System.EnvironmentVariableTarget]::Machine)
    [System.Environment]::SetEnvironmentVariable("Path", ((([string[]]@([System.Environment]::GetEnvironmentVariable("Path", [System.EnvironmentVariableTarget]::Process)) -split ";") | Where-Object { $_.Length -gt 0 -and (Split-Path -Path $_ -IsAbsolute) -and (Test-Path -Path $_ -IsValid) } | ForEach-Object { $_.TrimEnd("\") }) -join ";"), [System.EnvironmentVariableTarget]::Process)
}