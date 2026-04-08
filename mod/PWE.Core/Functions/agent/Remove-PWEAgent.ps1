Function Remove-PWEAgent{
	$agent = $pwe.env.agent
	if($IsWindows){
		Remove-LocalUser -Name "$agent"
	}
	if($IsLinux){
		userdel -r "$agent"
	}
}