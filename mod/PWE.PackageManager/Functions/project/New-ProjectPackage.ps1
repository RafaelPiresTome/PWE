Function New-ProjectPackage{
	param([String]$Path,
	[String]$Name)
	$mypath = ""
	if(($null -eq $path) -or ($path -eq "")){
		$mypath = (get-location).Path
	}else{
		$mypath = $path
	}
	Copy-item -Path "$pwepm_path/template/ProjectName/*" -Destination "$mypath/PackageName" -recurse
	
	$proj = get-content "$mypath/PackageName/ProjectName.proj.yaml"
	$proj = $proj.replace("ProjectName","$Name")
	set-content -Path "$mypath/PackageName/ProjectName.proj.yaml" -Value $proj
	
	Rename-Item -Path "$mypath/PackageName/ProjectName.proj.yaml" -NewName "$($Name).proj.yaml"
	Rename-Item -Path "$mypath/PackageName/ProjectName.ps1" -NewName "$($Name).ps1"
}