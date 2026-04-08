Function Import-PWEPMModule {
	param([String]$Name)
	$conf = get-config
	$list = get-PWEPMModuleList
	foreach($item in $list){
		if($item.name -eq $Name){
			$path = resolve-path "$($conf.install)/ppm/pkg/$Name"
			import-module "$path" -global
		}
	}
}