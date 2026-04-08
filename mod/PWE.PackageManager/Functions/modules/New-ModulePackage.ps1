Function New-ModulePackage{
	param([String]$Path,
	[String]$Name)
	$mypath = ""
	if(($null -eq $path) -or ($path -eq "")){
		$mypath = (get-location).Path
	}else{
		$mypath = $path
	}
	Copy-item -Path "$pwepm_path/template/ModuleName/*" -Destination "$mypath/PackageName" -recurse
	
	$psd = get-content "$mypath/PackageName/ModuleName.psd1"
	$npsd = $psd.replace("ModuleName","$Name")
	set-content -Path "$mypath/PackageName/ModuleName.psd1" -Value $npsd
	
	Rename-Item -Path "$mypath/PackageName/ModuleName.psd1" -NewName "$($Name).psd1"
	Rename-Item -Path "$mypath/PackageName/ModuleName.psm1" -NewName "$($Name).psm1"
}