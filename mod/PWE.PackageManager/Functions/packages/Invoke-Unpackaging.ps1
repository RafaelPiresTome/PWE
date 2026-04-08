function Invoke-Unpackaging {
	param([String]$Name, [String]$Version, [String]$repo)
	
	$config = get-config
	$find = ""
	$myrepo = @{}
	if(($null -eq $repo) -or ($repo -eq "")){
		Foreach($elem in $config.source.list){
			if($elem.status -eq "active"){
				$path = "$($elem.path)"
				if($path -match "https://" -or $path -match "http://"){
					$index = convertfrom-yaml (curl -k "$($path)/ppm/pkg/index.yaml" -s | out-string)
				}
				else{
					$index = get-yaml -path "$($path)/ppm/pkg/index.yaml"
				}
				$search = $index.list | where-object {$_.Name -eq $Name}
				if($null -ne $search){
					$myversion = ""
					if(($null -eq $Version) -or ($Version -eq "")){
						$version = "latest"
						$myversion = (get-packagefromsource -name $Name -version $version -repo "$($elem.name)").Version
					}
					elseif($Version -eq "latest"){
						$myversion = (get-packagefromsource -name $Name -version $version -repo "$($elem.name)").Version
					}
					else{
						$myversion = $version
					}
					$searchver = $search | where-object { $_.version -eq $myversion }
					if($null -ne $searchver){
						$find = $searchver
						$myrepo = $elem
					}
				}
			}
			else{
				write-host "No package found on active repositories ..."
			}
		}
	}
	elseif(($null -ne $repo) -and ($repo -ne "")){
		$elem = get-repo -name $repo
		if($elem.status -eq "active"){
			$path = "$($elem.path)"
			if($path -match "https://" -or $path -match "http://"){
				$index = convertfrom-yaml (curl -k "$($path)/ppm/pkg/index.yaml" -s | out-string)
			}
			else{
				$index = get-yaml -path "$($path)/ppm/pkg/index.yaml"
			}
			$search = $index.list | where-object {$_.Name -eq $Name}
			if($null -ne $search){
				$myversion = ""
				if(($null -eq $Version) -or ($Version -eq "")){
					$myversion = (get-packagefromsource -name $Name -version $version -repo "$($elem.name)").Version
				}
				else{
					$myversion = $Version
				}
				$searchver = $search | where-object { $_.version -eq $myversion }
				if($null -ne $searchver){
					$find = $searchver
					$myrepo = $elem
				}
			}
		}
	}
	
	if(($null -ne $find) -and ($find -ne "")){
		$findpath = "$($config.install)/ppm/pkg/$($find.Name)"
		if($myrepo.path -match "https://" -or $myrepo.path -match "http://"){
			$tgzpath = "$($pwe.env.tmppath)/$($find.Name).$($find.Version).tgz"
			curl -k "$($myrepo.path)/ppm/pkg/$($find.Name).$($find.Version).tgz" -s -o "$tgzpath"
		}
		else{
			$tgzpath = "$($myrepo.path)/ppm/pkg/$($find.Name).$($find.Version).tgz"
		}
		New-Item -Path "$findpath" -ItemType Directory
		tar -xzvf "$tgzpath" -C "$findpath"
	}
}