function Invoke-StateShow {
	param([string]$Name,[String]$repo)
	
	Write-PWELog -Name ppm -Level INFO -PSHost -String "Showing state $Name from repo $repo !"
	
	$frepo = get-repo -Name $repo
	
	if($frepo.status -eq "active"){

		$index = get-yaml -path "$($frepo.Path)/ppm/state/index.yaml"
		
		$res = $index.list | where-object {$_ -eq "$Name"}
		$show = get-yaml -path "$($frepo.Path)/ppm/state/$($res).yaml"
		
		return $Show
		
	}
}