Function Uninstall-PWE{
	# Starting Log File
	Start-Transcript -Path "$($env:PWEInstallPath)\tmp\pweuninstall.log" -Force
	
	pwe profile.apply	
	
	# Uninstall ssh
	Import-Module "PWE.PackageManager"
	if($iswindows -and ($pwe.env.ssh -eq "true")){ppm package.uninstall @{name="openssh4pwe"}}

	# Uninstalling WebServer
	if($pwe.env.role -eq "server"){
		pwe server.uninstall
		pwe key.deactivate
	}
	
	# Uninstall Chocolatey
	if($IsWindows -and ($pwe.env.choco -eq "true")){Uninstall-PWEChocolatey}
	
	# Unset Environment
	Remove-PWEInstallPath
	
	# Stopping Log File
	Stop-Transcript
}