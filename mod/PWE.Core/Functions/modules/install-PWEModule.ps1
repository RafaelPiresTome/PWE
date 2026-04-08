function Install-PWEModule {
	param([String]$Name,
	[switch]$All)
	if($All){
		Foreach($mod in (get-childitem "$($pwe.Env.ModPath)")){
			Import-Module $mod
			. "$($pwe.Env.ModPath)/$mod/tools/install.ps1"
		}
	}
	else{
		Import-Module "$($Name)"
		. "$($pwe.Env.ModPath)/$($Name)/tools/install.ps1"
	}
}

Export-ModuleMember -Function Install-PWEModule