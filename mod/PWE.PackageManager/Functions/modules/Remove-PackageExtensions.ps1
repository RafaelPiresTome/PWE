Function Remove-PackageExtensions{
	param([string]$Name)
	$config = get-config
	if(Test-Path "$($config.install)/ppm/pkg/$($name)"){
		$packageconfig = get-yaml -path "$($config.install)/ppm/pkg/$($name)/$($name).ppm.yaml"
		foreach($ext in $packageconfig.global.extensions){
			invoke-pwepm module.remove @{name="$ext"}
		}
	}
}