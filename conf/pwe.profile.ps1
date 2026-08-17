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

# Additional, named module-path profiles (see `pwe modpath.add/enable/disable`) - the
# ones marked Enabled get added, on top of the core mod/ directory set above, plus
# whichever names cmd/Invoke-pwe.ps1's -Profiles passed down for this session only.
$global:pwe.modprofiles = get-yaml "$($env:PWEInstallPath)/conf/modprofiles.yaml"
$sessionModProfiles = @()
if($env:PWE_SESSION_MODPROFILES){ $sessionModProfiles = $env:PWE_SESSION_MODPROFILES -split "," }
if($null -ne $pwe.modprofiles.list){
	foreach($mp in @($pwe.modprofiles.list | where-object { $_.Enabled -or ($sessionModProfiles -contains $_.Name) })){
		$env:PSModulePath += "$($separator)$($mp.Path)"
	}
}

# Variables for Windows :
if($IsWindows){
	$env:PATH += "$($separator)$($env:PWEInstallPath)/app/nssm/win64/"
}

# Powershell core is set as the default powershell shell for remote purposes
$PSSessionConfigurationName = 'PowerShell.7'

Set-PWELogPath -Path "$($pwe.env.StorePath)/pwe/log"
