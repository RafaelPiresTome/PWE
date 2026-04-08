Function Install-PWE{
	# Starting Log File
	Start-Transcript -Path "$($env:PWEInstallPath)/tmp/pweinstall.log" -Force
	
	# Set Environment
	Set-PWEInstallPath -Path $env:PWEInstallPath
	Set-PWEEnvironmentFile
	. Set-PWEProfile
	$env:PATH
	
	# Install Chocolatey
	if($IsWindows -and ($pwe.env.choco -eq "true") ){Install-PWEChocolatey}
	
	# Install PWE.PackageManager
	Install-PWEModule -Name "PWE.PackageManager"
	
	# Install ssh
	if($iswindows -and ($pwe.env.ssh -eq "true")){ppm package.install @{name="openssh4pwe"}}
	
	# Installing WebServer
	if($pwe.env.role -eq "server"){
		pwe key.activate
		pwe server.install
	}
	
	# Stopping Log File
	Stop-Transcript
}