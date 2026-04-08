 # Set environment variables
if($IsWindows){$separator = ";"}
if($IsLinux){$separator = ":"}
$env:PSModulePath += "$($separator)$($env:PWEInstallPath)/mod"
$env:Path += "$($separator)$($env:PWEInstallPath)/bin$($separator)$($env:PWEInstallPath)/cmd"

# Import powershell-yaml module
Import-Module "powershell-yaml"
Import-Module "PWE.Core"

# Set variables
$global:pwe = [hashtable]::Synchronized(@{})
$global:pwe.env = get-yaml "$($env:PWEInstallPath)/conf/env.yaml"
$global:pwe.prj = get-yaml "$($env:PWEInstallPath)/conf/projects.yaml"
$global:pwe.info = get-yaml "$($env:PWEInstallPath)/conf/pwe.yaml"

# Variables for Windows :
if($IsWindows){
	$env:PATH += "$($separator)$($env:PWEInstallPath)/app/nssm/win64/"
}

# Powershell core is set as the default powershell shell for remote purposes
$PSSessionConfigurationName = 'PowerShell.7'

Set-PWELogPath -Path "$($pwe.env.StorePath)/pwe/log"
