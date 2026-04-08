Function Get-PWEKeyFile {
	if(test-path "$($pwe.env.confpath)/pwe.key"){
		return get-content "$($pwe.env.confpath)/pwe.key"
	}
}