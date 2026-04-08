Function Import-PWEDag{
	param(
		[Parameter(Mandatory=$True)]
		[string]$name
	)
	
	if(!(Test-Path "$($pwe.env.repopath)/pwe/dag/$($name).yaml")){
		write-output "Dag $($name) doesn't exist !"
		return $false
	}
	$yaml = get-yaml -path "$($pwe.env.repopath)/pwe/dag/$($name).yaml"
	
	$DagName = $Name
	
	if($null -eq $pwe.dag){
		$pwe.dag = @{}
	}
	
	$pwe.dag.$DagName = $yaml.list
	
}