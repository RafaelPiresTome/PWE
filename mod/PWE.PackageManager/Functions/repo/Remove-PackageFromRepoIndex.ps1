Function Remove-packageFromrepoindex {
	param([String]$Name)
	$repo = get-repo -Name $Name
	$index = get-yaml -path "$($repo.Path)/ppm/pkg/index.yaml"
	for($i=0; $i -lt $index.list.count; $i++){
		if($index.list[$i].Name -eq $Name){
			$index.list[$i] = $null
		}
	}
	set-yaml -yaml $index -Path "$($repo.Path)/ppm/pkg/index.yaml"
}