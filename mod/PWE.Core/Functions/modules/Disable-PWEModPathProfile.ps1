Function Disable-PWEModPathProfile{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name
	)

	$confpath = "$($pwe.env.confpath)/modprofiles.yaml"
	if(!(Test-Path $confpath)){ return }

	$yaml = get-yaml -path $confpath
	if($null -eq $yaml.list){ return }

	$existing = $yaml.list | where-object { $_.Name -eq $Name }
	if($null -ne $existing){
		$existing.Enabled = $false
		set-yaml -yaml $yaml -path $confpath
	}
}
