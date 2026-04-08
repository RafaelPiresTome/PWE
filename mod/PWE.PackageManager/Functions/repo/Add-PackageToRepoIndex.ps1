Function add-packagetorepoindex {
	param([String]$repo, [hashtable]$data, [string]$hash)
	$frepo = get-repo -Name $repo
	$index = get-yaml -path "$($frepo.Path)/ppm/pkg/index.yaml"
	$search = $index.list | where-object {$_.Name -eq "$($data.Name)" -and ($_.Version -eq "$($data.Version)")}
	if($null -eq $search){
		$index.list += @(@{Name = $data.Name; Version = $data.Version; Kind = $data.Kind; Hash = $hash; Dependencies = $data.dependencies} )
	}
	else{
		$c = 0
		for($i=0; $i -lt $($index.list.count); $i++){
			if($index.list[$i] -eq $search){$c=$i; break}
		}
		$index.list[$c].Hash = $hash
	}
	set-yaml -yaml $index -Path "$($frepo.Path)/ppm/pkg/index.yaml"
}