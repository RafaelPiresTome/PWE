# PWEInstallPath must be known before elevation-relaunch (needs it to find
# conf/elevate.ps1/conf/resolve-pwsh.ps1) and before loading the profile.
$env:PWEInstallPath = (resolve-path "$PSScriptRoot/..").path

# Script elevation (Windows only) - shared with cmd/Invoke-pwe.ps1's -Admin switch.
. "$($env:PWEInstallPath)/conf/elevate.ps1"
. "$($env:PWEInstallPath)/conf/resolve-pwsh.ps1"
if(-not (Test-PWEIsElevated)){
	$pwshExe = Resolve-PWEPwshExecutable -PWEInstallPath $env:PWEInstallPath
	Start-Process -FilePath $pwshExe -Verb RunAs -ArgumentList @("-NoProfile", "-NoExit", "-File", $MyInvocation.MyCommand.Definition, "-elevated") -WindowStyle Hidden
	Exit
}

# Load PWE Main Profile
. "$($env:PWEInstallPath)/conf/pwe.profile.ps1"

# Running PWE Installation
. pwe main.install
