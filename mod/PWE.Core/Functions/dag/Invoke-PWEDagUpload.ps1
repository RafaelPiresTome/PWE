Function Invoke-PWEDagUpload{
	param(
		[Parameter(Mandatory=$True)]
		[string]$path
	)
	
	$mypath = resolve-path $path | select -expand path
	$yaml = get-yaml -path $mypath
	
	$DagName = $yaml.global.name

	if(!(Test-Path "$($pwe.env.repopath)/pwe/dag/$($DagName).yaml")){
		Copy-item -Path "$mypath" -Destination "$($pwe.env.repopath)/pwe/dag/$($DagName).yaml" -Force
	}	
}