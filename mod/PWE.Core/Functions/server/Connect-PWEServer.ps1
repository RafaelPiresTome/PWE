Function Connect-PWEServer{
	$url = $pwe.env.url
	$agent = $pwe.env.agent
	
	$uri = [System.Uri]$url
	$hostname = $uri.Host
	
	ssh "$($agent)@$($hostname)"
}