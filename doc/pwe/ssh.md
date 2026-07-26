# Introduction
In powershell core versions, Microsoft has introduced the "Powershell Remoting over SSH concept". The main purpose of the SSH section is to use properly this powershell property with SSH keys and trying to reduce second hop issues.

Another objective is to run commands into a group of SSH hosts.

# SSH

## Prerequisites

Before doing any ssh action, you must install SSH. You can use PWE's built-in functions (please check the next chapter).

It is recommended to use PWE's SSH built-in functions with a PWE agent account. Please check "Agent" section.

## Configuring SSH 

Here are some actions co configure SSH using PWE : 
- To install SSH using PWE (mostly for windows) : 
``` powershell
pwe ssh.install
```
- To configure SSH using PWE (mostly by modifying PWE/conf/sshd_config.lin for linux or PWE/conf/sshd_config.win for windows) : 
``` powershell
pwe ssh.apply
```
- To remove SSH using PWE (mostly for windows) : 
``` powershell
pwe ssh.uninstall
```

## Full Example

Here are the main steps manipulate SSH with PWE : 
- register a SSH host (it will perform an ssh-copy-id): 
``` powershell
pwe ssh.register @{hostname="MY_SSH_HOST";  OS="LINUX"}
```
- get all registered SSH hosts : 
``` powershell
pwe ssh.registered
```
- unregister a SSH host : 
``` powershell
pwe ssh.unregister @{hostname="MY_SSH_HOST"}
```
- add 3 SSH host sessions (stored within $pwe): 
``` powershell
pwe ssh.add @{hostname="MY_SSH_HOST"; size=3}
```
- remove a SSH host session: 
``` powershell
pwe ssh.add @{SID="MY_SSH_HOST-2"}
```
- connect to a SSH host session: 
``` powershell
pwe ssh.connect @{SID="MY_SSH_HOST-0"}
```
- run command into a SSH host session: 
``` powershell
pwe ssh.connect @{SID="MY_SSH_HOST-0"; scriptblock={ipconfig}}
```
- call command for a registered ssh host : 
``` powershell
pwe ssh.call @{hostname="MY_SSH_HOST"; scriptblock={ipconfig}}
```
- copy file into a registered ssh host : 
``` powershell
pwe ssh.copy @{hostname="MY_SSH_HOST"; path="/my/file/or/dir"; destination="/my/file/or/dir"}
```

# SSHG or SSH Groups

## Prerequisites
In order to use SSH groups, the wanted SSH hosts should be registered with PWE.

Before running any SSH command, and if you want to modify SSH options, please check PWE/conf/ssh.yaml file.

## Full Example

Here are the main steps manipulate SSHG with PWE : 
- register a SSHG : 
``` powershell
pwe sshg.add @{name="MY_SSHG_NAME";  hosts=@("host_a","host_b", ...)}
```
- list all SSHG : 
``` powershell
pwe sshg.list @{name="MY_SSHG_NAME";  hosts=@("host_a","host_b", ...)}
```
- run command into all hosts within a SSHG : 
``` powershell
pwe sshg.call @{name="MY_SSHG_NAME"; scriptblock={ipconfig}}
```
- add a host to an existing SSHG (no-op if already a member) : 
``` powershell
pwe sshg.host.add @{name="MY_SSHG_NAME"; hostname="host_c"}
```
- remove a single host from an existing SSHG (the group itself stays) : 
``` powershell
pwe sshg.host.remove @{name="MY_SSHG_NAME"; hostname="host_c"}
```
- unregister a SSHG : 
``` powershell
pwe sshg.remove @{name="MY_SSHG_NAME"}
```

To dynamically modifying a SSHG, please modify PWE/store/pwe/ssh/index.yaml file.