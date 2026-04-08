function set-installpath {
	param([string]$path,[switch]$Force)
	$conf = get-config
	$conf.install = $path
	$installPath = (resolve-path "$PSScriptRoot/../../index.yaml").Path
	if($Force){
		copy-item -path "$installPath" -Destination "$($path)/ppm/pkg" -Force
	}
	else{
		copy-item -path "$installPath" -Destination "$($path)/ppm/pkg"
	}
	
	set-config -yaml $conf
}