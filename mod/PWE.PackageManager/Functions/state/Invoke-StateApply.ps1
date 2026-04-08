Function Invoke-StateApply{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name,
		[String]$Data,
		[String]$Repo
	)
	Write-PWELog -Name ppm -Level INFO -PSHost -String "Applying state $Name with parameters $Data from repo $repo !"
	$yaml = Get-StateContent -Name $Name -Data $data -Repo $Repo
	$result = @()
	foreach($item in $yaml.list){
		$check = $false
		$i = 0
		while($i -lt $item.roles.count -and !$check){
			$check = Test-Role -Name $item.roles[$i]
			$i++ 
		}
		
		if($check){
			$modulename = $item.ressource.split("/")[0]
			$classname = $item.ressource.split("/")[1]
			import-module "$modulename"
			$obj = New-Object -TypeName $classname -ArgumentList $item.properties
			
			$obj.set()
			
			$result += @([PSCustomObject]@{
				id = $item.id 
				HasChanged = $obj.HasChanged
			})
		}
	}
	
	return @{
		id = $name
		result = $result
		changed = ($result | where-object {$_.HasChanged -eq $true})
		total = ($result.HasChanged | where-object {$_ -eq $true}).count
	}
}