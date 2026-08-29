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

## Running pwe from outside a bootstrapped shell (installed or portable)

`cmd/Invoke-pwe.ps1` (`cmd/Invoke-pwe.sh` for Linux/macOS/WSL, `cmd/Invoke-pwe.cmd` for plain `cmd.exe`/Explorer/a scheduled task with no PowerShell-specific setup at all) is a standalone launcher for when you're not already in a shell that's sourced `conf/pwe.profile.ps1` — `cmd.exe`, an older Windows PowerShell 5.1 session, a scheduled task — **or when PWE isn't installed at all**. It self-locates the PWE root from its own position, so it works unchanged whether this folder lives at a fixed, registered location or was just copied wholesale to a USB key, a network share, or a different drive letter/machine — no `Install-PWE.ps1` step and nothing written to `$PROFILE.AllUsersAllHosts` required. It bootstraps through `conf/init.ps1`, which derives every `conf/env.yaml` `*Path` key fresh from that resolved root instead of trusting the file's own (possibly stale, different-machine) absolute paths:
``` powershell
# run one command line, then exit
Invoke-pwe.ps1 -Command "pwe dag.list"

# drop into an interactive, bootstrapped pwsh session (the default with no switch)
Invoke-pwe.ps1 -Enter

# connect to the PWE agent if one exists on this machine (pwe agent.test), otherwise
# print a message pointing at `pwe agent.add` instead of failing
Invoke-pwe.ps1 -Connect
```
From Linux/macOS/WSL:
``` bash
./cmd/Invoke-pwe.sh -Command "pwe dag.list"
```
From plain `cmd.exe` (or a double-click in Explorer, a scheduled task's "Program/script" field, etc. — no PowerShell knowledge required):
``` bat
cmd\Invoke-pwe.cmd -Command "pwe dag.list"
```
Any of the three also accepts `-PSEnvs <name1>,<name2>` to enable psenvs (see below) for that one session only, without touching `conf/psenvs.yaml`, and `-Modules <name1>,<name2>` to `Import-Module` specific modules once bootstrapped — useful together, since a psenv only makes its modules *importable*, not actually imported (PowerShell's own autoloading only kicks in on first use of one of the module's commands):
``` powershell
Invoke-pwe.ps1 -Enter -PSEnvs "customer-a" -Modules "CustomerA.Tools"
```
A module that fails to import prints a warning and is skipped — it doesn't abort the rest of the bootstrap or the other requested modules.

`Invoke-pwe.cmd` is a thin dispatcher, not a reimplementation: it just finds something able to run `Invoke-pwe.ps1` (`pwsh.exe` on `PATH` if present, else the always-present Windows PowerShell 5.1 `powershell.exe`) and hands off — every real decision (root, `pwsh` resolution, bootstrap) still happens inside the one `.ps1`. This is also why `Invoke-pwe.ps1`'s own `pwsh`-resolution logic is written to tolerate running under 5.1 itself (`$IsWindows` doesn't exist there), not just under 7+.

### Which `pwsh` PWE actually runs under

`conf/resolve-pwsh.ps1` (`Resolve-PWEPwshExecutable`) answers this once, the same way, everywhere PWE spawns a pwsh process — `Invoke-pwe.ps1`, `conf/init.ps1`, `cmd/Install-PWE.ps1`, and `Start-PWEProject` (spawning a project's own process) all call it instead of each guessing independently. Resolution order:

1. `conf/env.yaml`'s **`PwshExe`** — an explicit **full path** to the binary to use. Empty by default; set this to plug PWE into a portable PowerShell Core build anywhere on disk (a USB key, a network share, wherever) and every nested pwsh spawn PWE does will use that exact binary too, not just the entry point.
2. A bundled runtime at `app/pwsh/` — reserved for a future fully-offline distribution, not shipped by default.
3. `conf/env.yaml`'s `pwshPath` (a directory) + the platform's exe name — the original convention.
4. Whatever `pwsh` resolves to on `PATH`.
5. `$PSHOME` + the platform's exe name — the pwsh actually running the current process, as a last resort.

`conf/init.ps1` stores the resolved answer at `$pwe.env.PwshExe` for the rest of the session to reuse.

`conf/init.ps1` is the shared bootstrap core behind both this and `conf/pwe.profile.ps1` — the installed profile flow calls it with `-TrustEnvPaths` (an installed PWE's `env.yaml` is known to describe this exact machine, so its absolute paths are trusted as-is), while `Invoke-pwe.ps1`/`.sh` omit that switch so paths are always derived fresh from wherever the script is actually running from — correct in both the installed and portable case, since an installed PWE's root and its `env.yaml`-described root are the same place anyway.

### Auto-elevation (`-Admin`)

`Invoke-pwe.ps1`/`.cmd`/`.sh` (and, sharing the same check, `cmd/Install-PWE.ps1`) accept `-Admin`. **Windows only** — Linux has no UAC-equivalent here, a command needing root just fails with its normal permission error, same as without `-Admin`. If the current process isn't already elevated, `-Admin` relaunches the exact same bootstrap+command under a new UAC-elevated `pwsh` (`conf/elevate.ps1`'s `Test-PWEIsElevated`) instead of running inline, then exits the original (non-elevated) process — you'll get the standard UAC consent prompt:
``` powershell
Invoke-pwe.ps1 -Admin -Command "pwe service.install @{name='PWS'; path='...'}"
```
Already elevated? `-Admin` is a no-op and it just runs inline, same as without the switch.

## Upgrading an installed PWE (`update-pwe.ps1`)

`cmd/update-pwe.ps1` upgrades a *separate, already-installed* PWE instance from this copy — the fleet scenario: this checkout is the "new version," `-TargetPath` points at wherever the older install actually lives (a different machine's install, or a different local path):
``` powershell
./cmd/update-pwe.ps1 -TargetPath "D:\Deployed\PWE" -WhatIf   # preview first
./cmd/update-pwe.ps1 -TargetPath "D:\Deployed\PWE"            # then actually run it
./cmd/update-pwe.ps1 -TargetPath "\\server\share\PWE" -Admin  # elevate first if needed (Windows)
```
What it does, precisely:
- **`mod/` and `cmd/`** — every file here that's new or changed gets copied into the target. Nothing already in the target that isn't present here is ever deleted, unless you pass `-Prune` — a target may have extra modules installed via `ppm package.install` (kind `module`) that this copy of PWE knows nothing about.
- **`conf/`'s own scripts** (`pwe.profile.ps1`, `init.ps1`, `resolve-pwsh.ps1`, `elevate.ps1`) get the same additive-copy treatment — they're PWE's code, not user data.
- **`conf/`'s config files** (`env.yaml`, `ppm.yaml`, `pwe.yaml`, `projects.yaml`, `psenvs.yaml`, `ssh.yaml`) get a **key-level merge**, never a file overwrite: a key that's new in this version and missing from the target's copy gets added; every key the target already has keeps its existing value, always. The one structural change so far — `modprofiles.yaml` becoming `psenvs.yaml` — is migrated automatically, preserving every registered psenv.
- **Never touched, under any flag**: `store/` (installed-package index, logs, DAG state, databases), `repo/` (the package catalog), `proj/` (installed project instances), the target's secrets (`pwe.key`, `agent.pwd`, `pwe_dps_agent*`), `conf/ppm.yaml.save`, and `conf/sshd_config.*`.
- The target's `conf/` is backed up first (to `<target>/tmp/update-pwe-backup-<timestamp>/`) unless `-SkipBackup` is passed. Safe to run more than once — an already-up-to-date target reports everything as unchanged.

## psenvs

Beyond PWE's own core module directory (`ModPath` in `conf/env.yaml`, always loaded), you can register additional, named module directories — **psenvs** — in `conf/psenvs.yaml` and turn them on/off with `psenv.*` (see the command table below). The name/idea borrows from Python's `venv`: a psenv is a named, switchable extra location on `$env:PSModulePath`, useful for keeping a customer- or environment-specific set of modules separate from PWE's own. `conf/pwe.profile.ps1`/`conf/init.ps1` add every psenv marked `Enabled` to `$env:PSModulePath` on bootstrap — and `psenv.add`/`.remove`/`.enable`/`.disable` also update the *current* session's `$env:PSModulePath` immediately, so there's no need to start a new session just to pick up the change:
``` powershell
pwe psenv.add @{Name="customer-a"; Path="D:\CustomerA\mod"}
pwe psenv.list
pwe psenv.disable @{Name="customer-a"}
```
Enable one for a single session only (without touching `conf/psenvs.yaml`) via `Invoke-pwe.ps1`/`.cmd`/`.sh`'s `-PSEnvs`:
``` powershell
Invoke-pwe.ps1 -Enter -PSEnvs "customer-a"
```

## Command history

`pwe` and `ppm` share one command history (`store/pwe/log/history.jsonl`) covering both aliases, most recent first — list it, search it by substring, and rerun any past entry by its `Index` (from either `history.list` or `history.search`) without retyping it:
``` powershell
# every command run so far (both pwe and ppm), most recent first
pwe history.list

# only the last N
pwe history.list @{Last=10}

# only one alias
pwe history.list @{Alias="ppm"}

# search by substring
pwe history.search @{Query="dag.start"}

# rerun entry #3 from either of the above
pwe history.rerun @{Index=3}
```
`history.rerun` replays the exact original line as typed, so it works for a `ppm ...` entry too (and vice versa) — it isn't limited to whichever alias you call it from.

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
| psenv.add         | Register a psenv - a named, additional module directory (enabled by default) | [String]$Name; [String]$Path                |
| psenv.remove      | Unregister a psenv                                    | [String]$Name                                              |
| psenv.list        | List registered psenvs and whether they're enabled    | |
| psenv.enable      | Turn a psenv on (adds its path to $env:PSModulePath immediately, this session included) | [String]$Name |
| psenv.disable     | Turn a psenv off                                       | [String]$Name                                              |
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
| history.list      | list the shared pwe/ppm command history, most recent first | [Int]$Last; [String]$Alias                             |
| history.search    | search the shared command history for a substring      | [String]$Query                                             |
| history.rerun     | rerun a past command by its history.list/.search Index | [Int]$Index                                                |


