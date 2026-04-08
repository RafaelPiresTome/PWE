Function Remove-PWEDag{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name
	)
	$pwe.dag.remove("$name")
}