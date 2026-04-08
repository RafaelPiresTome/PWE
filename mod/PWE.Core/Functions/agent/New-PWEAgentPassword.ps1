Function New-PWEAgentPassword {
	param([String]$Password)
	if(Test-Path "$($pwe.env.confpath)/agent.pwd"){
		remove-item -force "$($pwe.env.confpath)/agent.pwd"
	}
	$pwd = pwe key.convert @{password="$Password"}
	$pwd | out-file -encoding default "$($pwe.env.confpath)/agent.pwd"
}