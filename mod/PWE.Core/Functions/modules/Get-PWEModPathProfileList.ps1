Function Get-PWEModPathProfileList{

	$confpath = "$($pwe.env.confpath)/modprofiles.yaml"
	if(!(Test-Path $confpath)){ return @() }

	$yaml = get-yaml -path $confpath
	if($null -eq $yaml.list){ return @() }

	return @($yaml.list | foreach-object { [PSCustomObject]$_ })
}
