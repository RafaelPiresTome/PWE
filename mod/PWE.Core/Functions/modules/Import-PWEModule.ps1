function Import-PWEModule {
	param([String]$Name,
	[switch]$All,
	[Switch]$Verbose)
	if($All){
		Foreach($mod in (get-childitem "$($pwe.Env.ModPath)")){
			if($Verbose){Import-Module $mod -verbose}else{Import-Module $mod}
		}
	}
	else{
		if($Verbose){Import-Module "$($pwe.Env.ModPath)\$($Name)" -verbose}else{Import-Module "$($pwe.Env.ModPath)\$($Name)"}
	}
}

Export-ModuleMember -Function Import-PWEModule