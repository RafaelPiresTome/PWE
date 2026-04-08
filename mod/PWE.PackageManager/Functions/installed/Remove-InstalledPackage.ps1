Function Remove-InstalledPackage{
	param([String]$Name)
	$installed = get-installed
	for($i=0; $i -lt $installed.count; $i++){
		if($installed[$i].Name -eq "$name"){
			$installed[$i] = $null
		}
	}
	$installed = @($installed | Where { $null -ne $_ -and $_ -ne ""})
	set-installed -yaml $installed
}