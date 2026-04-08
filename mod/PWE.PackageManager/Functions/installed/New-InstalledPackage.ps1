Function New-InstalledPackage{
	param([String]$Name)
	$installed = @(get-installed)
	$conf = get-config
	$pkg = get-yaml -path "$($conf.install)/ppm/pkg/$Name/$Name.ppm.yaml"
	$find = $installed | where-object { $_.Name -eq "$Name" }
	if(($null -eq $find) -or ($find -eq "")){
		$installed += @(@{Name=$Name; Kind = $pkg.global.kind; Version = $pkg.global.version})
		set-installed -yaml $installed
	}
}