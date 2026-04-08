Function New-RepoSource {
	param([String]$Name,[String]$path,[switch]$Force)
	$conf = get-config
	$search = ($conf.source.list | where-object {$_.Name -eq $Name})
	
	if($null -eq $search){
		$conf.source.list += @(@{name="$Name"; path="$($path)"})
	}
	$indexPath = (resolve-path "$PSScriptRoot/../../index.yaml").Path
	if(!(test-path "$($path)/ppm")){New-Item -Path "$($path)/ppm" -ItemType Directory}
	if(!(test-path "$($path)/ppm/pkg")){New-Item -Path "$($path)/ppm/pkg" -ItemType Directory}
	if($Force){
		copy-item -path "$indexPath" -Destination "$($path)/ppm/pkg" -force
	}
	else{
		copy-item -path "$indexPath" -Destination "$($path)/ppm/pkg"
	}
	set-config -yaml $conf
}