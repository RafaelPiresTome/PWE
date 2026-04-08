Function Add-ModuleToPWE{
	param([String]$Name)
	$conf = get-config
	$list = get-PWEPMModuleList
	foreach($item in $list){
		if(($item.name -eq $Name) -and ($null -ne $pwe.env.modpath)){
			copy-item -Path "$($conf.install)/ppm/pkg/$Name" -Destination "$($pwe.env.modPath)" -recurse -force
		}
	}
}