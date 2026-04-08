Function Disable-Repo{
	param([String]$Name)
	$conf = get-config
	for($i=0; $i -lt $conf.source.list.count; $i++){
		if($conf.source.list[$i].Name -eq "$name"){
			$conf.source.list[$i].status = "inactive"
		}
	}
	set-config -yaml $conf
}