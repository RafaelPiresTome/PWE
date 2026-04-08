### AUTO ELEVATION
if($IsWindows){
If ((New-Object Security.Principal.WindowsPrincipal $([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator) -eq $false)
{
	Start-Process powershell.exe -Verb RunAs -ArgumentList ('-noprofile -noexit -file "{0}" -elevated -WindowStyle hidden' -f ($myinvocation.MyCommand.Definition))
	Exit
}
}

# Running PWE Uninstallation
. pwe main.uninstall

