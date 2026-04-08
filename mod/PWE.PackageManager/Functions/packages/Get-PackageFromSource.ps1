Function Get-PackageFromSource{
	param([string]$Name,[string]$Version,[String]$Kind,[string]$Repo)
	$frepo = get-repo -Name $repo
	if($frepo.status -eq "active"){
		
		$index = get-yaml -path "$($frepo.Path)/ppm/pkg/index.yaml"
		
		$res = $index.list | where-object {$_.Name -match "$Name"} | where-object {$_.Kind -match "$Kind"}
		if($res.length -eq 1){
			$res.version = [System.Version]$res.version
		}else{
			for($i=0;$i -lt $res.length;$i++){
				$res[$i].version = [System.Version]$res[$i].version
			}
		}
		
		if($version -eq "latest"){
			return @($res | where-object {$_.Name -match "$Name"} | sort-object version -Descending | foreach {[PSCustomObject]$_})[0]
		}
		return $res | where-object {$_.Version -match "$version"} | foreach {[PSCustomObject]$_}
	}
}