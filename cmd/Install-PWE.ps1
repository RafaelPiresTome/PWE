# Script Elevation
if($IsWindows){
If ((New-Object Security.Principal.WindowsPrincipal $([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator) -eq $false)
{
	Start-Process powershell -Verb RunAs -ArgumentList ('-noprofile -noexit -file "{0}" -elevated -WindowStyle hidden' -f ($myinvocation.MyCommand.Definition))
	Exit
}
}

# Import PWE.Core module
$env:PWEInstallPath = (resolve-path "$PSScriptRoot/..").path

# Load PWE Main Profile 
. "$($env:PWEInstallPath)/conf/pwe.profile.ps1"

# Running PWE Installation
. pwe main.install
