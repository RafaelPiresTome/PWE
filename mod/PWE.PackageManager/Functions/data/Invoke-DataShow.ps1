function Invoke-DataShow {
	param([string]$Name,[String]$repo)
	
	$frepo = get-repo -Name $repo
	
	if($frepo.status -eq "active"){
	
		$index = get-yaml -path "$($frepo.Path)/ppm/data/index.yaml"
		
		$res = $index.list | where-object {$_ -eq "$Name"}
		
		$show = get-yaml "$($frepo.Path)/ppm/data/$($res).yaml"
		
		return $Show
		
	}
}