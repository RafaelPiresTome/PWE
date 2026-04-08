function Invoke-DataList {
	param([string]$Name,[String]$repo)
	
	$frepo = get-repo -Name $repo
	
	if($frepo.status -eq "active"){
		
		$index = get-yaml -path "$($frepo.Path)/ppm/data/index.yaml"
		
		$res = $index.list | where-object {$_ -match "$Name"}
		
		return $res
	}
}