function Set-PWESSHPassword{
	param([Parameter(Mandatory=$True)]
        [string]$Password
	)
	# Set SSH_ASKPASS settings 
	if($IsLinux){$Env:SSH_ASKPASS="$($env:PWEInstallPath)/cmd/ssh_askpass.sh"}
	if($IsWindows){$Env:SSH_ASKPASS="$($env:PWEInstallPath)/cmd/ssh_askpass.bat"}
	$Env:DISPLAY = 'dummy:0'
	$Env:SSH_ASKPASS_REQUIRE = 'Force'
	
	# create $PWEInstallPath\conf\ssh.txt file
	set-content -path "$($env:PWEInstallPath)/tmp/ssh.txt" -value (convertto-securestring "$Password" -asplaintext | convertfrom-securestring -key (pwe key get))
	
}

Export-ModuleMember -Function Set-PWESSHPassword