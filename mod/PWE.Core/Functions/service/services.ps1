<#
.SYNOPSIS
    Installs a PowerShell script as a service.
.DESCRIPTION
    Creates a service from a PowerShell script.
    Uses NSSM on Windows and systemd on Linux.
.EXAMPLE
    Install-PWEService -Name MyService -ScriptPath C:\Scripts\MyScript.ps1
.EXAMPLE
    Install-PWEService -Name MyService -ScriptPath /home/user/myscript.ps1
#>
function Install-PWEService {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)] [string]$Name,
        [Parameter(Mandatory)] [string]$ScriptPath
    )
    if (-not (Test-Path $ScriptPath)) { throw "Script path '$ScriptPath' not found." }
    if ($PSCmdlet.ShouldProcess($Name, "Install service")) {
        if ($IsWindows) {
            if (-not (Get-Command "nssm.exe" -ErrorAction SilentlyContinue)) {
                throw "nssm.exe not found in PATH."
            }
            nssm install $Name "pwsh.exe" "-File `"$ScriptPath`""
            Start-PWEService -Name $Name -PassThru
        }
        elseif ($IsLinux) {
            $serviceFile = @"
[Unit]
Description=$Name

[Service]
ExecStart=/usr/bin/pwsh -File $ScriptPath
Restart=always

[Install]
WantedBy=multi-user.target
"@
            $unitPath = "/etc/systemd/system/$Name.service"
            $serviceFile | sudo tee $unitPath | Out-Null
            sudo systemctl daemon-reload
            sudo systemctl enable $Name
            Start-PWEService -Name $Name -PassThru
        }
    }
}

<#
.SYNOPSIS
    Removes a service.
.DESCRIPTION
    Removes a PowerShell script service installed via Install-PWEService.
.EXAMPLE
    Remove-PWEService -Name MyService
#>
function Remove-PWEService {
    [CmdletBinding(SupportsShouldProcess)]
    param([Parameter(Mandatory)] [string]$Name)
    if ($PSCmdlet.ShouldProcess($Name, "Remove service")) {
        if ($IsWindows) {
            if (-not (Get-Command "nssm.exe" -ErrorAction SilentlyContinue)) {
                throw "nssm.exe not found in PATH."
            }
            Stop-PWEService -Name $Name -Force
            nssm remove $Name confirm
        }
        elseif ($IsLinux) {
            Stop-PWEService -Name $Name -Force
            sudo systemctl disable $Name
            sudo rm "/etc/systemd/system/$Name.service"
            sudo systemctl daemon-reload
        }
    }
}
