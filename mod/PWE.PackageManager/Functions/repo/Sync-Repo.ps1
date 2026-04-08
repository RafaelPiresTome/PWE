Function Sync-Repo{
	param([String]$Name)
	if($pwe.env.role -eq "server"){
		$conf = get-config
		$myname = $conf.source.default
		if($conf.source.list.name.contains($Name) -and ($Name -ne "")){
			$myname = $name
		}
		
		$obj = ($conf.source.list | where-object { $_.Name -eq $myname})
		if($Obj.path -match "http://" -or $Obj.path -match "https://"){
			Write-output "Cannot synchronize a web path... Please create a repo to the local directory you want to synchronize !"
		}
		else{
			if($myname -eq "ppmrepo" -and !(Test-path "$($obj.Path)")){
				$Obj.path = "$($pwe.env.repopath)"
				for($i=0; $i -lt $conf.source.list.count; $i++){
					if($conf.source.list[$i].Name -eq "ppmrepo"){
						$conf.source.list[$i].Path = $Obj.path
					}
				}
			}
			set-config -yaml $conf
			
			New-RepoSource -Name $myname -Path $obj.path -Force
			
			foreach($elem in (get-childitem "$($obj.path)/ppm/pkg" | where-object {$_.Name -match ".tgz"}).FullName){
				
				$item = $elem -replace "\^@","" -replace "`0",""
				$data = get-packagedata -path "$item"
				$hash = (get-filehash "$item").hash
				add-packagetorepoindex -repo $myname -data $data -hash $hash
			}
		}
	}
	elseif($pwe.env.role -eq "client"){write-output "Skiping repo synchronization because PWE is configured as a client."}
	else{write-output "No role found for PWE ..."}
}