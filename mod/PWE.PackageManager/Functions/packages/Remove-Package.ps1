Function remove-package {
	param([String]$Name)
	$config = get-config
	if(Test-Path "$($config.install)/ppm/pkg/$($name)"){
		Remove-Item -Path "$($config.install)/ppm/pkg/$Name" -recurse -Force
	}
}