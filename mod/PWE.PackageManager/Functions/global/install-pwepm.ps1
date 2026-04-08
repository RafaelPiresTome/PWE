Function Install-pwepm{
	#Setting global config
	$conf = get-config

	# configure storage of installed packages
	if(!(test-path "$($conf.install)")){
		$conf.install = "$($pwe.env.storepath)"
		set-config -yaml $conf
	}
	
	if($pwe.env.role -eq "Server"){
		write-host "Synchonize all repos"
		if($conf.source.list.count -ne 0){
			Foreach($elem in $conf.source.list){
				sync-repo -Name "$($elem.name)"
				"$($elem.name) synchronized successfully !" | Write-PWELog -name ppm -level INFO -PSHost
			}
		}
		else{
			"configuration list is empty" | Write-PWELog -name ppm -level WARN -PSHost
		}
	}
	
	"configuring url for ppmwebrepo " | Write-PWELog -name ppm -level INFO -PSHost
	$config = get-config
	$config.source.list[1].path = "$($pwe.env.url)api/v2"
	set-config -yaml $config
	
	"Synchronizing the install directory ..." | Write-PWELog -name ppm -level INFO -PSHost
	sync-installed
	"install directory $($conf.install) synchronized successfully !" | Write-PWELog -name ppm -level INFO -PSHost
}