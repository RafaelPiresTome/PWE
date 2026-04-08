Function Remove-PackageInput{
	param([String]$Name)
	Remove-Variable -Name "$($Name)_input" -Force -Scope Global -ErrorAction 'Ignore'
}