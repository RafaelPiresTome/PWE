Function Add-PackageInput{
	param([String]$Name,[string]$var)
	if(($null -ne $var) -and (test-path $var)){
		New-Variable -Name "$($Name)_input" -Value (get-yaml -path "$var") -Scope Global -Force
	}
	elseif(($null -ne $var) -and !(test-path $var)){
		$yaml = (convertfrom-yaml ($var | out-string))
		New-Variable -Name "$($Name)_input" -Value $yaml -Scope Global -Force
	}
}