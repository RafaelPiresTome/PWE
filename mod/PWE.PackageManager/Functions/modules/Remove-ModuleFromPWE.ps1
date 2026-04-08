Function Remove-ModuleFromPWE{
	param([String]$Name)
	$conf = get-config
	$list = get-PWEPMModuleList
	foreach($item in $list){
		if(($item.name -eq $Name) -and ($null -ne $pwe.env.modpath)){
			remove-item -Path "$($pwe.env.modPath)/$Name" -recurse -force
		}
	}
}