# Uninstallation

There are three levels of removal, from lightest to heaviest:

1. **Standard uninstall** — removes what `main.install` set up (server, SSH, Chocolatey, environment variable). Leaves your data (installed packages, projects, logs, SSH registrations, DAGs) in place.
2. **Complete uninstall** — standard uninstall *plus* wiping all PWE-managed data (packages, projects, SSH groups/hosts, tmp files, Chocolatey packages).
3. **Manual cleanup** — removing the PWE folder and the PowerShell profile PWE installed, for when you want no trace of PWE left on the machine at all.

## 1. Standard uninstallation

```powershell
& "$env:PWEInstallPath/cmd/Uninstall-PWE.ps1"
```

This self-elevates if needed and calls `pwe main.uninstall`, which runs `Uninstall-PWE` (defined in [`mod/PWE.Core/Functions/main/Uninstall-PWE.ps1`](../mod/PWE.Core/Functions/main/Uninstall-PWE.ps1)). In order, it:

1. Starts a transcript log at `tmp/pweuninstall.log`.
2. Re-applies PWE's profile (`pwe profile.apply`) to make sure `pwe`/`ppm` are available for the rest of the script.
3. Uninstalls OpenSSH via `ppm package.uninstall @{name="openssh4pwe"}` if `conf/env.yaml` has `ssh: true`.
4. If `Role: server`, uninstalls the PWS service (`pwe server.uninstall`) and deactivates the PWE license key (`pwe key.deactivate`).
5. Uninstalls the embedded Chocolatey if `choco: true`.
6. Removes the machine-wide `PWEInstallPath` environment variable.
7. Stops the transcript.

**What this does *not* do:** it does not touch `ppm`-installed packages/projects (other than `pws` if you were a server), does not remove SSH host registrations or SSH groups, does not clear `tmp/`, and does not remove `conf/pwe.profile.ps1` from PowerShell's all-users profile file — so `pwe`/`ppm` generally remain callable until you also run the steps below or delete the profile.

## 2. Complete uninstallation

To also strip every package, project, SSH registration and temporary file PWE manages, run `Clear-PWEDirectories.ps1` **before** the standard uninstall (it uses `pwe`/`ppm` commands, so PWE still needs to be functional at this point).

If you created a PWE agent account (`pwe agent.add`, see `conf/env.yaml`'s `agent` key), remove it first — neither `Clear-PWEDirectories.ps1` nor `Uninstall-PWE.ps1` does this for you:

```powershell
pwe agent.remove
```

Then:

```powershell
cd $env:PWEInstallPath/cmd
./Clear-PWEDirectories.ps1
```

This script (see [`cmd/Clear-PWEDirectories.ps1`](../cmd/Clear-PWEDirectories.ps1)):

1. Uninstalls every registered PWE project (`pwe project.list` → `pwe project.uninstall`).
2. Removes every SSH group (`pwe sshg.list` → `pwe sshg.remove`).
3. Unregisters every SSH host (`pwe ssh.registered` → `pwe ssh.unregister`).
4. Uninstalls every `ppm`-installed package (`ppm installed.get` → `ppm package.uninstall`), unless `-SkipPackages` is passed.
5. Uninstalls every local Chocolatey package (`choco list --local-only` → `choco uninstall`), unless `-SkipChoco` is passed.
6. Clears `tmp/`, `store/pwe/proj/`, `app/chocolatey/lib-bkp/` and `app/chocolatey/logs/`.

Optional switches:

```powershell
./Clear-PWEDirectories.ps1 -SkipPackages   # keep ppm-installed packages
./Clear-PWEDirectories.ps1 -SkipChoco      # keep Chocolatey packages
```

Then run the standard uninstall as described above:

```powershell
& "$env:PWEInstallPath/cmd/Uninstall-PWE.ps1"
```

## 3. Removing every trace (profile + install directory)

The standard/complete uninstall never deletes the PowerShell profile file PWE copied itself into, and never deletes the PWE folder itself (since it's your working copy). To finish the job:

**Remove the PWE profile from PowerShell:**

```powershell
& "$env:PWEInstallPath/cmd/Remove-PSProfile.ps1"
```

This deletes `$PROFILE.AllUsersAllHosts` (i.e. `$PSHOME/profile.ps1`) outright — see [`cmd/Remove-PSProfile.ps1`](../cmd/Remove-PSProfile.ps1). After this, `pwe` and `ppm` will no longer be available in new PowerShell sessions. If other tools rely on the all-users-all-hosts profile, back it up first.

**Delete the install directory:**

Once uninstalled and the profile removed, the `PWE` folder (e.g. `D:\PWE`) itself can be deleted like any other folder. Do this manually — PWE never deletes its own install directory, and if `RepoPath`/`StorePath` point outside `PWEInstallPath` (a shared location), make sure that's what you intend before removing it, since other PWE clients may depend on it.

**Leftover Windows registry tweaks:** if you ever ran `cmd/Set-PWETunning.ps1` or `cmd/Set-PWSHAsDefaultSSHShell.ps1`, note that no script reverts them. Manually review/remove `HKLM:\SOFTWARE\Policies\Microsoft\SystemCertificates\ChainEngine\Config` and the `DefaultShell` value under `HKLM:\SOFTWARE\OpenSSH` if you want a fully pristine machine.

## Recommended order

For a full, clean removal:

```powershell
pwe agent.remove                  # 1. remove the PWE agent account, if one was created

cd $env:PWEInstallPath/cmd
./Clear-PWEDirectories.ps1        # 2. wipe packages/projects/SSH/tmp data
./Uninstall-PWE.ps1               # 3. uninstall server/ssh/choco, unset env var
./Remove-PSProfile.ps1            # 4. remove PWE from the pwsh profile
# 5. manually delete the PWE folder
# 6. (optional) review the registry tweaks mentioned above
```

## See also

- [How PWE works](architecture.md) — to understand what each directory holds before deciding what to keep or wipe.
- [Installation](installation.md) — to reinstall afterwards.
