Function Get-ModuleTemplate {
	param([String]$Path)
	$mypath = ""
	if(($null -eq $path) -or ($path -eq "")){
		$mypath = (get-location).Path
	}else{
		$mypath = $path
	}
	Copy-item -Path "$pwepm_path/template/ModuleName" -Destination "$mypath" -recurse
}