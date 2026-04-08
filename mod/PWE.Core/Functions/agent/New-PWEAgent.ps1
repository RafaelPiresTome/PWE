Function New-PWEAgent{
	$agent = $pwe.env.agent
	$pwd = get-content "$($pwe.env.confpath)/agent.pwd"
	if(Test-Path "$($pwe.env.confpath)/agent.pwd"){
		if($IsWindows){
			$pwd = get-content "$($pwe.env.confpath)/agent.pwd"
			$Password = pwe key.secure @{string="$pwd"}
			$params = @{
				Name        = "$agent"
				Password    = $Password
				FullName    = "$agent"
				Description = 'PWE Agent User'
			}
			New-LocalUser @params
			$GrpName = (Get-LocalGroup | where {$_.Name -match "Admin"})[0].Name
			Add-LocalGroupMember -Group "$GrpName" -Member "$agent"
			
			$acl = get-acl "$($env:PWEInstallPath)"
			$Ar = new-object System.security.AccessControl.FileSystemAccessRule("$agent","FullControl","ContainerInherit,ObjectInherit","None","Allow")
			$acl.SetAccessRule($ar)
			Set-Acl "$($env:PWEInstallPath)" $Acl
			
		}
		if($IsLinux){
			$password = pwe key.revert @{string="$pwd"}
			useradd -g users -G wheel "$agent"
			echo "$password" | passwd --stdin "$agent"
			
			chmod -R 755 $env:PWEInstallPath
		}
		if($pwe.env.role -eq "server"){
			write-output "generating key pairs files"
			$domain = $pwe.env.url.replace("https://","").split(":")[0].replace("/","")
			remove-item -force "$($pwe.env.confpath)/$($agent)*"
			ssh "$($agent)@localhost" "ssh-keygen -t rsa -f `"`$(`$pwe.env.confpath)/$($agent)`" -N `"`" && new-item `"`$HOME/.ssh/`" -ItemType Directory  && copy-item `"`$(`$pwe.env.confpath)/$($agent)*`" -destination `"`$HOME/.ssh/`" && ssh-add `"`$HOME/.ssh/$($agent)`""
		}
	}else{
		write-output "File $($pwe.env.confpath)/agent.pwd doesn't exist ..."
	}
}