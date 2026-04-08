Function Get-StateContent{
	param(
		[Parameter(Mandatory=$True)]
		[String]$name,
		[String]$data,
		[String]$repo
	)
	
	$datastr = (Invoke-DataShow -Name $Data -Repo $Repo | convertto-yaml) -join "`n"
	
	$mydata = convertfrom-yaml $datastr
	
	$MyString = (Invoke-StateShow -Name $Name -Repo $Repo | convertto-yaml) -join "`n"
	
	$ForYaml = update-psplaceholder -string $MyString -values $mydata
	
	$yaml = convertfrom-yaml $ForYaml
	
	return $yaml
}