Function Get-MediaFromSource{
	param([string]$Name,[string]$repo)
	$frepo = get-repo -Name $repo
	if($frepo.status -eq "active"){
		
		$index = get-yaml -path "$($frepo.Path)/ppm/medias/index.yaml"
		
		$res = $index | where-object {$_.Name -match "$Name"} | foreach {[PSCustomObject]$_}
		
		return $res
	}
}
