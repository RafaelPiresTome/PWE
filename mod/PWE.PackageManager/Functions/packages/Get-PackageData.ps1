Function Get-PackageData {
	param([String]$Path)
	if(Test-path "$path"){
		$pkgname = (get-item $path).Name.replace(".tgz","")
		$yamlfile = (tar tf "$Path" | Where-Object {$_ -match ".ppm.yaml" -and !($_ -match ".yaml.un~") -and !($_ -match ".yaml~")})
		$yamloutput = (tar xfO "$Path" "$yamlfile" | out-string)
		
		return (convertfrom-yaml $yamloutput).global
		
	}
	else{
		write-host "Package doesn't exist in this path"
	}
}