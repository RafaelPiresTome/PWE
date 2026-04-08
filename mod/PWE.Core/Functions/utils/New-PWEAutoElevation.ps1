Function New-PWEAutoElevation {
	param([switch]$Verbose)
	$pwsh = if(Test-Path "$($pwe.env.pwshpath)" ){"pwsh"}else{"powershell"}
	if($verbose){
		If ((New-Object Security.Principal.WindowsPrincipal $([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator) -eq $false)
		{
			Start-Process $pwsh -Verb RunAs -ArgumentList ('-noprofile -noexit -file "{0}" -elevated' -f ($myinvocation.MyCommand.Definition))
			Exit
		}
	}
	else{
		If ((New-Object Security.Principal.WindowsPrincipal $([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator) -eq $false)
		{
			Start-Process $pwsh -Verb RunAs -ArgumentList ('-noprofile -noexit -file "{0}" -elevated -WindowStyle hidden' -f ($myinvocation.MyCommand.Definition))
			Exit
		}
	}
}

Export-ModuleMember -Function New-PWEAutoElevation