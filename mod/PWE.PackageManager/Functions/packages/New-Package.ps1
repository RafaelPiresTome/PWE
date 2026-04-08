Function New-package {
	param([String]$Path,
	[String]$Name,
	[switch]$AsModule,
	[switch]$AsProject)
	$mypath = ""
	if(($null -eq $path) -or ($path -eq "")){
		$mypath = (get-location).Path
	}else{
		$mypath = $path
	}
	Copy-item -Path $pwepm_path/template/PackageName -Destination $mypath -recurse
	if($AsModule){ New-ModulePackage -Path $Path -Name $Name }
	elseif($AsProject){ New-ProjectPackage -Path $Path -Name $Name }
	$yaml = get-yaml "$mypath/PackageName/PackageName.ppm.yaml"
	$yaml.global.name = $Name
	if($AsModule){ $yaml.global.kind="module" }
	elseif($AsProject){ $yaml.global.kind="project" }
	else{ $yaml.global.kind="standard" }
	set-yaml -yaml $yaml -path "$mypath/PackageName/PackageName.ppm.yaml"
	Rename-Item -Path "$mypath/PackageName/PackageName.ppm.yaml" -NewName "$($Name).ppm.yaml"
	Rename-Item -Path "$mypath/PackageName" -NewName "$($Name)"
}