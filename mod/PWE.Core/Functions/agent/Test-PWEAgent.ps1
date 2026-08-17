Function Test-PWEAgent{
	$agent = $pwe.env.agent
	if($IsWindows){
		return $null -ne (Get-LocalUser -Name "$agent" -ErrorAction SilentlyContinue)
	}
	if($IsLinux){
		id "$agent" *>$null
		return ($LASTEXITCODE -eq 0)
	}
	return $false
}
