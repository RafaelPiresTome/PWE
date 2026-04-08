function Set-PWEProfile {
    	$PWEInstallPath = Get-PWEInstallPath
	
   	 $pwshProfile = "$($PROFILE.AllUsersAllHosts)"
	
	# Re-create an empty pwsh profile file if needed
	if((Test-Path "$pwshProfile") -and ((get-content "$($PWEInstallPath)/conf/pwe.profile.ps1") -eq (get-content "$pwshProfile"))){
		Write-host "PWE Profile file already set"
	}
	else{
		Write-host "setting PWE profile file for all Users and all hosts"
		copy-item -Path "$($PWEInstallPath)/conf/pwe.profile.ps1" -Destination "$pwshProfile" -Force
	}
	Write-host "loading PWE profile"
	. "$pwshProfile"
}

Export-ModuleMember -Function Set-PWEProfile