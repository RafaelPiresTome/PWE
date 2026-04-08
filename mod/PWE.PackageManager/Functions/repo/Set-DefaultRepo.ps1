Function Set-DefaultRepo{
	param([String]$Name)

	$repolist = Get-RepoList

	if($repolist.contains("$Name")){
		$conf = get-config
		$conf.source.default = $name
		set-config -yaml $conf
	}else{
		Write-output "Repo $Name doesn't exist ..."
	}
}