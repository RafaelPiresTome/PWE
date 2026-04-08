Function Get-Repo{
	param([String]$Name)
	$conf = get-config
	$myname = $conf.source.default
	if(($conf.source.list | select -expand name).contains("$Name")){
		return $conf.source.list | where-object { $_.Name -match "$Name"}
	}
	return $conf.source.list | where-object { $_.Name -eq $MyName }
}