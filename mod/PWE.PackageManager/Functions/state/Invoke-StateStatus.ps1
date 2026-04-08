Function Invoke-StateStatus{
	param(
		[Parameter(Mandatory=$True)]
		[String]$name,
		[String]$data,
		[String]$Repo
	)
	
	Write-PWELog -Name ppm -Level INFO -PSHost -String "Getting state status from state $Name with parameters $Data and from repo $repo !"
	
	$yaml = Get-StateContent -Name $Name -data $data -Repo $Repo
	$StateStatus = $True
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
			
			$result += @([PSCustomObject]@{
				id = $item.id 
				test = $obj.test()
				get = $obj.get()
			})
			
			$StateStatus = $StateStatus -and ($obj.test())
		}
		
	}
	
	return @{
		id = $name
		result = $result
		status = if($StateStatus){"Applied"}else{"incomplete"}
	}
}