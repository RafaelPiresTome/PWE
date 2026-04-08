Function Get-PWEModuleHelp {
	param([String]$Name,[String]$Options)
	
	if(Test-Path "$($pwe.env.modpath)/$($Name)/readme.md"){
		convertfrom-markdown "$($pwe.env.modpath)/$($Name)/readme.md" | select -expand html | out-file "$($pwe.env.storepath)/pwe/mod/$($Name).html" -encoding default -force
		if($Options -ne "noshow"){. "$($pwe.env.storepath)/pwe/mod/$($Name).html"}
	}
}