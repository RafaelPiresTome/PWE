# Prerequisites
--- 
## Modules 

The Following modules are prerequisites to using PWE.Core module (if they were suppressed from the "mod" directory) : 
* powershell-yaml 
* pode
* pode.web

## env.yaml

Before installing PWE, you have to configure $env:PWEInstallPath/conf/env.yaml file. 

Here are the different keys of env.yaml file : 

* Role [Server, Client] : Current role of PWE. "Server" will install and configure a PWE WebServer. "Client" will only configure the essential parameters for PWE.
* ssh [true, false] : if true, it will install ssh for PWE when running PWE's installation script and uninstall it when running PWE's uninstallation script.
* choco [true, false]: if true, it will install the embeded chocolatey for PWE when running PWE's installation script and uninstall it when running PWE's uninstallation script.
* url [http://..., https://...] : url for PWE WebServer. If the role is "Client", you can specify that url so that the PWE Client can retrieve a PWE WebServer for packages, medias, ... .
* BinPath [$env:PWEInstallPath/bin] : Full path to PWE's "bin" directory. This value can be set outside $env:PWEInstallPath directory.
* RepoPath [$env:PWEInstallPath/rpo] : Full path to PWE's "repo" directory. This value can be set outside $env:PWEInstallPath directory and as a shared directory.
* TmpPath [$env:PWEInstallPath/tmp] : Full path to PWE's "tmp" directory. This value can be set outside $env:PWEInstallPath directory.
* ModPath [$env:PWEInstallPath/mod] : Full path to PWE's "mod" directory. This value can be set outside $env:PWEInstallPath directory.
* PWEInstallPath [$env:PWEInstallPath] : Full path to PWE's install directory. This value will be automatically calculated.
* DocPath [$env:PWEInstallPath/doc] : Full path to PWE's "doc" directory. This value can be set outside $env:PWEInstallPath directory.
* AppPath [$env:PWEInstallPath/app] : Full path to PWE's "app" directory. This value can be set outside $env:PWEInstallPath directory.
* pwshPath [$PSHOME] : Full path to Powershell Core's installation directory. It can be changed if Powershell Core is not installed on it's default directory.
* CmdPath [$env:PWEInstallPath/cmd] : Full path to PWE's "cmd" directory. This value can be set outside $env:PWEInstallPath directory.
* StorePath [$env:PWEInstallPath/store] : Full path to PWE's "store" directory. This value can be set outside $env:PWEInstallPath directory and as a shared directory.
* ProjPath [$env:PWEInstallPath/proj] : Full path to PWE's "proj" directory. This value can be set outside $env:PWEInstallPath directory.
* ConfPath [$env:PWEInstallPath/conf] : Full path to PWE's "conf" directory. This directory should remain inside $env:PWEInstallPath directory.

# Setup
---
## Install and uninstall

To install PWE, use the following command :
```
$env:PWEInstallPath/cmd/Install-PWE.ps1
```

It will:
* Set PWEInstallPath environment variable
* Set the env.yaml environment file 
* Set PWE main profile file into powershell-core's global profile
* Install embeded Chocolatey if the OS is a Windows one (can be skipped if choco value in the "conf/env.yaml" is "false")
* Install module PWE.PackageManager
* Install OpenSSH (can be skipped if ssh value in the "conf/env.yaml" is "false")
* Install projects having cmd/install.ps1 file within their directory. Otherwize it will be skipped

To uninstall, replace 'Install' by 'Uninstall'.

For PWE modules configuration, please check $($pwe.env.modpath)/$ModuleName/readme.md file.

## Tunning

If you work offline, you will have some performances issues due to a certificate check that is unreacheable.

To bypass it, please go to $env:PWEInstallPath/cmd and run : ./Set-PWETunning.ps1

## Add reverse proxy to PWEServer

Here is an example of vhost with Apache HTTPD to add https to a PWEServer: 
```
### Virtual Host for PWEServer
Listen 9020

###SSL Session
SSLSessionCache "shmcb:${SRVROOT}/logs/ssl_scache(512000)"
SSLSessionCacheTimeout 300
SSLCryptoDevice builtin
KeepAlive On
KeepAliveTimeout 6
MaxKeepAliveRequests 400

###Cache configuration
CacheRoot "D:\Apache24\cacheroot"
CacheEnable disk "/"
CacheDirLevels 5
CacheDirLength 2

###Apache user access lock
EnableMMAP off
EnableSendFile on
AcceptFilter http none
AcceptFilter https none

<VirtualHost *:9020>

### Server name and alias	(To Adapt)
	ServerName pwes.dps-fr.com
	ServerAlias pwes.dps-fr.com
	
### ALL Log files	(To Adapt)
	ErrorLog logs/PWES_error_log
	TransferLog logs/PWES_access_log
	CustomLog	logs/PWES_ssl_request_log.txt "%t %h %{SSL_PROTOCOL}x %{SSL_CIPHER}x \"%r\" %b"
	
### Log level Configuration
	LogLevel warn
	SSLEngine on
	SSLProxyEngine On

### SSL certificate and server private key	(To Adapt)
	SSLCertificateFile D:/Apache24/conf/ssl/ca3dxserver.crt
	SSLCertificateKeyFile D:/Apache24/conf/ssl/ca3dxserver.key
	
	ProxyPreserveHost On
	ProxyRequests Off
	ServerName www.example.com
	ServerAlias example.com
	ProxyPass / http://localhost:9050/
	ProxyPassReverse / http://localhost:9050/
	
</VirtualHost>
```

# Use
--- 
## pwe alias
The alias is architectured as follow :
```
pwe [Command] [Parameters]
```
Where `Command` is a single dotted string (e.g. `dag.start`, `sshg.host.add`, not separate "section" and "command" arguments) and `Parameters` is a hashtable/PSObject. It can be run in two ways, like this :
```
pwe dag.start @{Name=[String]$DagName}
```
Or piped in, like this :
```
@{Name=[String]$DagName} | pwe dag.start
```
`pwe` accepts several hashtables piped in a single pipeline (each runs the command once), and normalizes whatever a command returns into `[hashtable]` form, so you can chain two calls directly:
```
pwe service.status @{Name="MyService"} | pwe service.stop
```

## All pwe commands

Run `pwe -Help` for the full, always-up-to-date command list, or `pwe <command> -Help` / `pwe -Help -Filter <text>` to look up one command or a family of commands (e.g. `pwe -Help -Filter dag`). The same reference lives in [doc/pwe/pwe_main.md](../../doc/pwe/pwe_main.md) if you'd rather read it outside a shell.


