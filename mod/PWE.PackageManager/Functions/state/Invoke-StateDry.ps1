Function Invoke-StateDry{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name,
		[String]$data,
		[String]$Repo
	)
	Write-PWELog -Name ppm -Level INFO -PSHost -String "Running state dry on $Name with parameters $Data from repo $repo !"
	$yaml = Get-StateContent -Name $Name -data $data -Repo $Repo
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
				ToChange = !($obj.test())
			})
		}
	}
	
	return @{
		id = $name
		result = $result
		ToChange = $result | where-object {$_.ToChange -eq $true}
		total = ($result.ToChange | where-object {$_ -eq $true}).count
	}
}