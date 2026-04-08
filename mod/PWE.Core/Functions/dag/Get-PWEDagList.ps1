Function Get-PWEDagList {
	
	return (get-childitem "$($pwe.env.repopath)/pwe/dag").Name.replace(".yaml","")
}