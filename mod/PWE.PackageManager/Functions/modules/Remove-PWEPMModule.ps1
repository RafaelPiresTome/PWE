Function Remove-PWEPMModule {
	param([String]$Name)
	$conf = get-config
	$list = get-PWEPMModuleList
	foreach($item in $list){
		if($item.name -eq $Name){
			remove-module "$Name"
		}
	}
}