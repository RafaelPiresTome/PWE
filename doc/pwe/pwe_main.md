# Introduction to PWE commands
There are two ways to run PWE : 
``` powershell
PS > pwe $command $parameters
PS > $parameters | pwe $command
```
where : 
- $Command is a string (please check below chapter)
- $Parameters is a powershell object or hashtable providing keys and values (please check below chapter)

`invoke-pwe` accepts `$Parameters` from the pipeline, and it's a real `process {}` block, so piping several hashtables in one pipeline runs the command once per hashtable (`$Command` itself is bound once, from the positional argument):
``` powershell
@{Name="host1"}, @{Name="host2"} | pwe service.status
```
Whatever a command returns is also normalized into `[hashtable]` (or an array of them) before it comes back — dictionaries and `PSCustomObject`s are converted key-by-key, recursively; everything else (strings, numbers, `FileInfo`, etc.) passes through unchanged. That's what makes chaining two calls work directly:
``` powershell
pwe service.status @{Name="MyService"} | pwe service.stop
```

## Running pwe from outside a bootstrapped shell

`cmd/Invoke-pwe.ps1` is a standalone launcher for when you're not already in a shell that's sourced `conf/pwe.profile.ps1` — `cmd.exe`, an older Windows PowerShell 5.1 session, a scheduled task. It always resolves `pwsh.exe` from `conf/env.yaml`'s `pwshPath` (not whatever `pwsh` happens to resolve to on `PATH`), then bootstraps and:
``` powershell
# run one command line, then exit
Invoke-pwe.ps1 -Command "pwe dag.list"

# drop into an interactive, bootstrapped pwsh session (the default with no switch)
Invoke-pwe.ps1 -Enter

# connect to the PWE agent if one exists on this machine (pwe agent.test), otherwise
# print a message pointing at `pwe agent.add` instead of failing
Invoke-pwe.ps1 -Connect
```
Any of the three also accepts `-Profiles <name1>,<name2>` to enable module-path profiles (see below) for that one session only, without touching `conf/modprofiles.yaml`.

## Module-path profiles

Beyond PWE's own core module directory (`ModPath` in `conf/env.yaml`, always loaded), you can register additional, named module directories in `conf/modprofiles.yaml` and turn them on/off with `modpath.*` (see the command table below) — useful for keeping a customer- or environment-specific set of modules separate from PWE's own. `conf/pwe.profile.ps1` adds every profile marked `Enabled` to `$env:PSModulePath` on bootstrap:
``` powershell
pwe modpath.add @{Name="customer-a"; Path="D:\CustomerA\mod"}
pwe modpath.list
pwe modpath.disable @{Name="customer-a"}
```

## Built-in help

`pwe` has its own `-Help` switch, so you don't have to leave the shell to look up a command. It reads straight from this same page (the table below), so it never drifts out of sync with it:
``` powershell
# lite: every command, name + one-line description
pwe -Help

# detail for one exact command (description + parameters)
pwe dag.start -Help

# free-text filter across command names AND descriptions (no -Help needed on the match)
pwe -Help -Filter dag
```

# All commands
Here are all PWE's available commands : 

| Commands          | Description                                           | Parameters                                                 |
|-------------------|-------------------------------------------------------|------------------------------------------------------------|
| main.install      | Install PWE                                           |                                                            |
| main.uninstall    | Uninstall PWE                                         |                                                            |
| tmp.clear         | Clear all files inside PWE's tmp directory            |                                                            |
| tmp.get           | Get PWE's tmp directory content                       |                                                            |
| profile.apply     | Apply PWE's profile as pwsh main profile file         |                                                            |
| profile.cat       | Show PWE's profile file                               |                                                            |
| modpath.add       | Register a named, additional module-path profile (enabled by default) | [String]$Name; [String]$Path                |
| modpath.remove    | Unregister a module-path profile                      | [String]$Name                                              |
| modpath.list      | List registered module-path profiles and whether they're enabled | |
| modpath.enable    | Turn a module-path profile on (adds its path to $env:PSModulePath on the next bootstrap) | [String]$Name |
| modpath.disable   | Turn a module-path profile off                        | [String]$Name                                              |
| key.get           | Get PWE's main key                                    |                                                            |
| key.activate      | Import PWE license module and create a new main key   |                                                            |
| key.deactivate    | Remove pwe license module                             |                                                            |
| key.convert       | Convert a string or password into encrypted string    | [String]$Password                                          |
| key.secure        | Convert encrypted string into secured string          | [String]$String                                            |
| key.revert        | Revert encrypted string into it's plain text value    | [String]$String                                            |
| server.install    | Install PWS                                           |                                                            |
| server.uninstall  | Uninstall PWS                                         |                                                            |
| server.start      | Start PWS service                                     |                                                            |
| server.stop       | Stop PWS service                                      |                                                            |
| server.restart    | Restart PWS service                                   |                                                            |
| server.status     | Get PWS service status                                |                                                            |
| server.connect    | Connect to the PWE WebServer (opens it in the browser)|                                                            |
| choco.install     | Install embedded OnPremise chocolatey                 |                                                            |
| choco.uninstall   | Uninstall embedded chocolatey                         |                                                            |
| service.install   | Install powershell script as a service                | [String]$Name; [String]$ScriptPath                         |
| service.uninstall | Uninstall service based on a powershell script        | [String]$Name                                              |
| service.start     | Start service                                         | [String]$Name                                              |
| service.stop      | Stop service                                          | [String]$Name                                              |
| service.restart   | Restart service                                       | [String]$Name                                              |
| service.status    | Get service status                                    | [String]$Name                                              |
| project.install   | Run powershell project installation script            | [String]$Name                                              |
| project.uninstall | Run powershell project uninstallation script          | [String]$Name                                              |
| project.test      | Run powershell project test script                    | [String]$Name                                              |
| project.upgrade   | Run powershell project upgrade script                 | [String]$Name                                              |
| project.init      | Initialize (load) a registered powershell project     | [String]$Name                                              |
| project.list      | Get list of installed powershell projects             | [String]$Name                                              |
| project.upload    | Upload powershell project from ppm installed packages | [String]$Name                                              |
| project.remove    | Remove powershell project from PWE                    | [String]$Name                                              |
| project.start     | Start service                                         | [String]$Name                                              |
| project.stop      | Stop service                                          | [String]$Name                                              |
| project.restart   | Restart service                                       | [String]$Name                                              |
| project.status    | Get service status                                    | [String]$Name                                              |
| agent.pwd         | Set PWE agent password before creation                | [String]$Password                                          |
| agent.add         | Create PWE agent user                                 |                                                            |
| agent.remove      | Remove PWE agent user                                 |                                                            |
| agent.connect     | Connect to PWE agent user                             |                                                            |
| agent.test        | Check whether the PWE agent user already exists       |                                                            |
| ssh.install       | Install pwe4openssh                                   |                                                            |
| ssh.uninstall     | Uninstall pwe4openssh                                 |                                                            |
| ssh.apply         | Apply SSH configuration file                          |                                                            |
| ssh.register      | Register SSH hosts                                    | [String]$HostName; [String]$OS                             |
| ssh.registered    | Get registered SSH hosts                              |                                                            |
| ssh.unregister    | Unregister SSH host                                   | [String]$HostName                                          |
| ssh.add           | Create a list of SSH Sessions                         | [String]$HostName; [Int]$Size                              |
| ssh.remove        | Remove SSH session from a list                        | [String]$SID                                               |
| ssh.connect       | Connect to a SSH Session                              | [String]$SID                                               |
| ssh.command       | Run scriptblock on a SSH Session                      | [String]$SID; [String]$ScriptBlock                         |
| ssh.call          | Run scriptblock directly to host without SSH session  | [String]$HostName; [String]$ScriptBlock                    |
| ssh.copy          | Copy local files or directory to hostname             |                                                            |
| sshg.add          | Create a new SSHG                                     | [String]$Name; [String]$Hosts                              |
| sshg.remove       | Remove SSHG                                           | [String]$Name                                              |
| sshg.list         | Get all SSHG                                          |                                                            |
| sshg.host.add     | Add a host to an existing SSHG                        | [String]$Name; [String]$HostName                           |
| sshg.host.remove  | Remove a host from an existing SSHG                   | [String]$Name; [String]$HostName                           |
| sshg.call         | Run command to all SSHG hosts                         | [String]$Name; [ScriptBlock]$ScriptBlock                   |
| job.start         | Start job in a specific session                       | [String]$SID; [String]$JID; [ScriptBlock]$ScriptBlock      |
| job.LoadBalance   | Start job in the first available session              | [String]$hostname; [String]$JID; [ScriptBlock]$ScriptBlock |
| job.get           | Get job status and result                             | [String]$JID                                               |
| job.stop          | Stop job                                              | [String]$JID                                               |
| job.remove        | Remove job                                            | [String]$JID                                               |
| dag.upload        | upload dag file                                       | [String]$Path                                              |
| dag.add           | add a host to a DAG's SSH session pool                | [String]$Name; [String]$Hostname                           |
| dag.list          | list all dags                                         |                                                            |
| dag.get           | get dags file content                                 | [String]$Name                                              |
| dag.import        | import dag yaml                                       | [String]$Name                                              |
| dag.init          | Initialize dag                                        | [String]$Name                                              |
| dag.start         | start dag                                             | [String]$Name                                              |
| dag.status        | get dag status                                        | [String]$Name                                              |
| dag.restart       | restart dag                                           | [String]$Name                                              |
| dag.retry         | retry dag job                                         | [String]$Name; [String]$JID                                |
| dag.save          | save dag results                                      | [String]$Name                                              |
| dag.stop          | stop dag                                              | [String]$Name                                              |
| dag.remove        | remove dag (stops jobs, deletes the repo definition and any schedule) | [String]$Name                              |
| dag.schedule.add  | schedule a DAG to run automatically (cron)            | [String]$Name; [String]$Cron                               |
| dag.schedule.remove | remove a DAG's schedule                             | [String]$Name                                              |
| dag.schedule.list | list all DAG schedules                                |                                                            |
| module.upload     | upload module from PPM installed packages             | [String]$Name                                              |
| module.remove     | remove module from PWE's main module directory        | [String]$Name                                              |
| module.help       | generate and show README.md module file in browser    | [String]$Name; [bool]$Show                                 |


