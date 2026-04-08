# Prerequisites
--- 
## modules 

The Following modules are prerequisites to using PWE.Core module (if they were suppressed from the "mod" directory) : 
* powershell-yaml : 
* pode : used for a PWE WebServer repository
* pode.web : used for a PWE WebServer repository
* EPS : used for states

## config.yaml

Before installing PPM, you have to configure $($env:pwe.env.modpath)/PWE.PackageManager/conf/config.yaml file. 

Here is an example of a config.yaml file with the recommanded parameters values : 

```
install: $($pwe.env.storepath)
source:
  list:
  - status: active
    path: $($pwe.env.repopath)
    name: ppmrepo
  - status: active
    path: $($pwe.env.url)/api/v2	# to change if a PWE WebServer is running
    name: ppmwebrepo
  default: ppmrepo					# Default repo name

```

# Setup
--- 
## Install and uninstall

PWE.PackageManager is installed when installing PWE.Core.

You can run it's installation with the 


# Use
--- 
## ppm alias

The alias is architectured as follow :
```
ppm [section] [command] [PSObject]
```
Command can be runned in two ways, like this : 
```
ppm [section] [command] [PSObject]
```
Or like this : 
```
[PSObject] | ppm [section] [command] 
```

## All pmm commands

```
ppm main			install
		
ppm package			new 		@{Name=[String]$PackageName; AsModule=[Bool]$TrueFalseOrSkip}
ppm package			pack 		@{Path=[String]$PathToPackageDirectory}
ppm package			list 		@{Name=[String]$PackageName; Version=[String]$PackageVersion; Repo=[String]$RepositoryName}
ppm package			data 		@{Path=[String]$PathToTGZPackage}
ppm package			download	@{Name=[String]$PackageName; Path=[String]$DownloadPath; Repo=[String]$RepositoryName}
ppm package			push		@{Path=[String]$PathToPackageDirectory; Repo=[String]$RepositoryName}
ppm package			remove		@{Name=[String]$PackageName; Version=[String]$PackageVersion; Repo=[String]$RepositoryName}
ppm package			install		@{Name=[String]$PackageName; Version=[String]$PackageVersion; Repo=[String]$RepositoryName; Input=[String]$FilePathOrYAML}
ppm package			uninstall	@{Name=[String]$PackageName; Version=[String]$PackageVersion; Repo=[String]$RepositoryName; Input=[String]$FilePathOrYAML}
ppm package			upgrade		@{Name=[String]$PackageName; Version=[String]$PackageVersion; Repo=[String]$RepositoryName; Input=[String]$FilePathOrYAML}
ppm package			test		@{Name=[String]$PackageName; Version=[String]$PackageVersion; Repo=[String]$RepositoryName; Input=[String]$FilePathOrYAML}
			
ppm sha256			sign		@{Path=[String]$PathToTGZPackage}
ppm sha256			check		@{Path=[String]$PathToTGZPackage}
		
ppm module			download	@{Path=[String]$DownloadPath}
ppm module			topwe		@{Name=[String]$PackageName}
ppm module			delete		@{Name=[String]$PackageName}
ppm module			list
ppm module			import		@{Name=[String]$PackageName}
ppm module			remove		@{Name=[String]$PackageName}
		
ppm media			download 	@{Name=[String]$MediaName; Path=[String]$DownloadPath; Repo=[String]$RepositoryName}
ppm media			sync 		@{Repo=[String]$RepositoryName}
ppm media			get 		@{Name=[String]$MediaName; Repo=[String]$RepositoryName}

ppm configuration 	get
ppm configuration	set 		@{yaml=[PSObject]$Yaml}
ppm configuration	save
ppm configuration	restore

ppm installed		get
ppm installed		set			@{yaml=[PSObject]$Yaml}
ppm installed		path		@{path=[String]$PathToInstalledDirectory}
ppm installed		sync

ppm repository		get			@{Name=[String]$RepositoryName}
ppm repository		list
ppm repository		new			@{Name=[String]$RepositoryName; Path=[String]$RepoUrlOrPath}
ppm repository		remove		@{Name=[String]$RepositoryName}
ppm repository		sync		@{Name=[String]$RepositoryName}
ppm repository		enable		@{Name=[String]$RepositoryName}
ppm repository		disable		@{Name=[String]$RepositoryName}

ppm state			apply 		@{Path=[String]$UrlOrPathToStateYAML; Data=[String]$UrlOrPathToDataYAML}
ppm state			dry			@{Path=[String]$UrlOrPathToStateYAML; Data=[String]$UrlOrPathToDataYAML}
ppm state			status		@{Path=[String]$UrlOrPathToStateYAML; Data=[String]$UrlOrPathToDataYAML}
ppm state			call		@{Host=[String]$SSHGName; Command=[String]$ApplyDryOrStatus; Path=[String]$UrlOrPathToStateYAML; Data=[String]$UrlOrPathToDataYAML}

```
