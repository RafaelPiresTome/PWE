function Sync-installed {
	$conf = get-config
	$install_path = $conf.install
	
	if(Test-Path "$($install_path)/ppm/pkg"){
		set-installpath -path "$($install_path)" -Force
	}
	else{
		$conf.install = "$($pwe.env.storepath)"
		$install_path = $conf.install
		set-installpath -path "$install_path" -Force
		set-config -yaml $conf
	}
	
	foreach($elem in (get-childitem "$($install_path)/ppm/pkg" -directory).Name){
		New-InstalledPackage -Name "$elem"
	}
}
