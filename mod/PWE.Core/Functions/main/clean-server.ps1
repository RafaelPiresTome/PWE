Function clear-server{
	remove-item -Path "$($pwe.env.TmpPath)/*" -Recurse -Force
}