Function Remove-RepoSource {
	param([String]$Name)
	$conf = get-config
	for($i=0; $i -lt $conf.source.list.count; $i++){
		if($conf.source.list[$i].Name -eq "$name"){
			$conf.source.list[$i] = $null
		}
	}
	$conf.source.list = @($conf.source.list | Where { $null -ne $_ -and $_ -ne ""})
	set-config -yaml $conf
}