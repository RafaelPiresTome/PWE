Function Remove-PWEModPathProfile{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name
	)

	$confpath = "$($pwe.env.confpath)/modprofiles.yaml"
	if(!(Test-Path $confpath)){ return }

	$yaml = get-yaml -path $confpath
	if($null -eq $yaml.list){ return }

	$yaml.list = @($yaml.list | where-object { $_.Name -ne $Name })

	set-yaml -yaml $yaml -path $confpath
}
