function Uninstall-PWEChocolatey{
	choco source remove -n=pwechoco
	
	remove-env -Name "ChocolateyInstall" -Scope Machine
	
	remove-env -Name "PATH" -Value "$($pwe.Env.AppPath)/chocolatey/bin" -Scope Machine
}

Export-ModuleMember -Function Uninstall-PWEChocolatey