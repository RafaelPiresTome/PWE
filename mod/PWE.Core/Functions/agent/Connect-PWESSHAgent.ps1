Function Connect-PWESSHAgent{
	$agent = $pwe.env.agent
	ssh "$($agent)@localhost"
}