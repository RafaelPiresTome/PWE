Function Get-MediaFromSource{
	param([string]$Name,[string]$repo)
	$frepo = get-repo -Name $repo
	if($frepo.status -eq "active"){
		
		# Media lives at <repo>/medias (no "ppm/" prefix) - matches where Sync-PPMMedia
		# writes the index and where Invoke-MediaDownload reads local files from; only
		# the HTTP route namespace groups it under /api/v2/ppm/medias for consistency.
		$index = get-yaml -path "$($frepo.Path)/medias/index.yaml"
		
		$res = $index | where-object {$_.Name -match "$Name"} | foreach {[PSCustomObject]$_}
		
		return $res
	}
}
