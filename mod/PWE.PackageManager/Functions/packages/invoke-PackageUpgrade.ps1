Function Invoke-PackageUpgrade {
	param([string]$name)
	$config = get-config
	if(Test-Path "$($config.install)/ppm/pkg/$($name)"){
		$packageconfig = get-yaml -path "$($config.install)/ppm/pkg/$($name)/$($name).ppm.yaml"
		$scriptpath = ""
		if($IsWindows){
			$scriptpath = "$($config.install)/ppm/pkg/$($name)/$($packageconfig.script.windows.upgrade)"
		}
		elseif($IsLinux){
			$scriptpath = "$($config.install)/ppm/pkg/$($name)/$($packageconfig.script.linux.upgrade)"
		}
		. "$scriptpath"
	}
}