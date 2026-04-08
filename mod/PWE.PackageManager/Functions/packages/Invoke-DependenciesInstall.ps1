Function Invoke-DependenciesInstall {
	param([string]$name)
	$config = get-config
	if(Test-Path "$($config.install)/ppm/pkg/$($name)"){
		$packageconfig = get-yaml -path "$($config.install)/ppm/pkg/$($name)/$($name).ppm.yaml"
		$installed = get-installed
		foreach($elem in $packageconfig.global.dependencies){
			$myversion = ""
			if(($null -eq $elem.Version) -or ($elem.Version -eq "")){
				$elem.version = "latest"
				$myversion = (get-packagefromsource -name $elem.name -version $elem.version -repo "$($elem.name)").Version
			}elseif($elem.Version -eq "latest"){
				$myversion = (get-packagefromsource -name $elem.name -version $elem.version -repo "$($elem.name)").Version
			}else{
				$myversion = $elem.version
			}
			$findname = $installed | where-object {($_.name -eq $elem.name)}
			if($null -eq $findname){
				Invoke-pwepm package.install @{name="$($elem.name)"; version="$($myversion)"}
			}
			else{
				Invoke-pwepm package.upgrade @{name="$($elem.name)"; version="$($myversion)"}
			}
		}
	}
}