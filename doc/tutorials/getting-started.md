# Getting started

This tutorial walks through a first install of PWE on a single machine, and your first `pwe`/`ppm` commands. It assumes PowerShell 7 is already installed.

## 1. Get PWE onto the machine

Copy or clone the PWE repository to where it should live permanently — this location becomes `$env:PWEInstallPath`, so avoid a temporary folder. This tutorial uses `D:\PWE`.

## 2. Choose a role and edit `conf/env.yaml`

Open `D:\PWE\conf\env.yaml` and decide:

- `Role: Client` if this machine should only use PWE's SSH/DAG/package tooling and, optionally, talk to a remote PWE WebServer.
- `Role: server` if this machine should also host the PWE WebServer (PWS) itself.

For a first try on a single, standalone machine, `Client` with `ssh: false` and `choco: false` is the fastest path — you can always flip these to `true` and re-run installation later. See [Installation](../installation.md#2-configure-confenvyaml) for what every key means.

## 3. Install

```powershell
cd D:\PWE
./cmd/Install-PWE.ps1
```

The window may re-launch elevated (Windows admin prompt) — that's expected. Let it finish; it writes a transcript to `tmp/pweinstall.log` if you need to check what happened.

## 4. Open a new PowerShell session

`pwe`/`ppm` are wired into PowerShell's *all-users-all-hosts* profile, so they're only available in **sessions started after** installation. Close your terminal and open a fresh `pwsh` window.

## 5. Try your first commands

```powershell
# confirm the PWE profile is the active one
pwe profile.cat

# inspect the live PWE environment object
$pwe.env

# see what ppm considers installed
ppm installed.get

# see what package repositories are configured
ppm repository.list

# browse PWE's own log of what ppm just did
Get-PWELog -Name ppm
```

If `$pwe.env` prints the hashtable you edited in `conf/env.yaml`, PWE is correctly wired into your session.

## 6. Where to go next

- [How PWE works](../architecture.md) — understand `repo/` vs `store/`, packages/projects/modules, and the `$pwe` object before building anything.
- [pwe command reference](../pwe/pwe_main.md) / [ppm command reference](../ppm/ppm_main.md) — full command tables.
- [Creating and publishing a package](create-and-publish-a-package.md) — package your own scripts for `ppm` to install elsewhere.
- [SSH & SSH groups](../pwe/ssh.md) and [DAGs](../pwe/dag.md) — if you plan to orchestrate other machines from this one.
- [Uninstallation](../uninstallation.md) — when you're done experimenting.
