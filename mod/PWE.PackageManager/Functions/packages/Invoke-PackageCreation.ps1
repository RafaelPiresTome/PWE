Function Invoke-PackageCreation {
	param(
	[String]$Name,
	[String]$Path,
	[string]$Kind
	)
	Write-PWELog -Name ppm -Level INFO -PSHost -String "Creating package $Name at path $Path with Kind $Kind !"
	if($Kind -eq "Module"){
		New-Package -Name $Name -path $Path -AsModule
	}
	elseif(($Kind -eq "Module") -and ($null -eq $Path -or $Path -eq "")){
		New-Package -Name $Name -AsModule
	}
	elseif($Kind -eq "Project"){
		New-Package -Name $Name -path $Path -AsProject
	}
	elseif(($Kind -eq "Project") -and ($null -eq $Path -or $Path -eq "")){
		New-Package -Name $Name -AsProject
	}
	else{
		New-Package -Name $Name -path $Path
	}
}