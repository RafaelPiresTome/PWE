function Set-PWESSHConfigurationFile {
	
	if($IsWindows){
		$sshd_config = "$($env:PROGRAMDATA)\ssh\sshd_config"
		$pwe_sshd_config = "$($pwe.env.ConfPath)/sshd_config.win"
	}
	if($IsLinux){
		$sshd_config = "/etc/ssh/sshd_config"
		$pwe_sshd_config = "$($pwe.env.ConfPath)/sshd_config.lin"
	}
	
	if(!(test-path "$($sshd_config).bkp")){
		copy-item -Path "$($sshd_config)" -Destination "$($sshd_config).bkp" -Force
	}
	
	copy-item -Path "$($pwe_sshd_config)" -Destination "$($sshd_config)" -Force
	
	if($IsWindows){
		pwe service restart @{Name="sshd"}
	}
	if($IsLinux){
		pwe service restart @{Name="sshd.service"}
	}
}

Export-ModuleMember -Function Set-PWESSHConfigurationFile