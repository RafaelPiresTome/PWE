# Introduction to PPM commands

`ppm` (PWE.PackageManager) is PWE's package manager: it creates, publishes, installs, upgrades and removes packages, modules, media, "states" and "data" bundles, and manages package repositories.

Like `pwe`, there are two ways to call it:
``` powershell
PS > ppm $command $parameters
PS > $parameters | ppm $command
```
where:
- `$Command` is a string (see the table below)
- `$Parameters` is a PowerShell object or hashtable providing keys and values

`invoke-pwepm` accepts `$Parameters` from the pipeline through a real `process {}` block, so piping several hashtables in one pipeline runs the command once per hashtable (`$Command` itself is bound once, from the positional argument):
``` powershell
@{Name="pkg1"}, @{Name="pkg2"} | ppm package.remove @{Repo="ppmrepo"}
```
Whatever a command returns is also normalized into `[hashtable]` (or an array of them) before it comes back, even where the underlying function builds a `PSCustomObject` (e.g. `package.list`) — dictionaries and `PSCustomObject`s are converted key-by-key, recursively; everything else (strings, numbers, etc.) passes through unchanged. That's what makes chaining two calls work directly, mutating the hashtable in between if the next command needs an extra key:
``` powershell
ppm package.list @{Name="my-tool"; Repo="ppmrepo"} | Select-Object -First 1 |
    ForEach-Object { $_.Path = "C:\downloads"; $_ } | ppm package.download
```

## Built-in help

`ppm` has its own `-Help` switch, so you don't have to leave the shell to look up a command. It reads straight from this same page (the table below), so it never drifts out of sync with it:
``` powershell
# lite: every command, name + one-line description
ppm -Help

# detail for one exact command (description + parameters)
ppm package.push -Help

# free-text filter across command names AND descriptions (no -Help needed on the match)
ppm -Help -Filter media
```

See [How PWE works](../architecture.md#4-repo-vs-store-how-packages-travel) for the repo/store model these commands operate on.

# All commands

| Commands | Description | Parameters |
|----------|--------------|------------|
| main.install | Synchronize all active repositories and the local installed-package index. Run automatically once when `PWE.PackageManager` is installed. | |
| package.new | Scaffold a new package from the built-in template (`standard`, `module` or `project` kind) at the given path | `[String]$Name; [String]$Path; [String]$Kind` |
| package.pack | Archive a package folder into a `<name>.<version>.tgz` in place | `[String]$Path` |
| package.list | List package(s) available in a repository's index, optionally filtered by name/version/kind | `[String]$Name; [String]$Version; [String]$Kind; [String]$Repo` |
| package.data.check | Read and return a package's `<name>.ppm.yaml` metadata | `[String]$Path` |
| package.download | Download/copy a package archive from a repository without installing it | `[String]$Name; [String]$Path; [String]$Repo` |
| package.push | Publish a packed `.tgz` (and its index entry) to a repository. If the repository is a PWE WebServer URL, the archive is relayed over HTTP to that server's own `/api/v2/upload` route (`kind="package"`) instead of writing to disk directly | `[String]$Path; [String]$Repo` |
| package.remove | Remove a package version from a repository's index/catalog (not a local uninstall) | `[String]$Name; [String]$Version; [String]$Repo` |
| package.install | Install a package: unpack, install its dependencies, import extensions, run its install script, run its test script, then index it as installed | `[String]$Name; [String]$Version; [String]$Repo; $Input` |
| package.uninstall | Uninstall an installed package: run its uninstall script, remove its files, remove it from the local installed index | `[String]$Name; [String]$Version; [String]$Repo; $Input` |
| package.upgrade | Replace an installed package with a newer version: remove the old one, unpack/install the new one, run its upgrade + test scripts | `[String]$Name; [String]$Version; [String]$Repo; $Input` |
| package.test | Run an installed package's test script | `[String]$Name` |
| sha256.sign | Compute and write a SHA-256 hash file for a path | `[String]$Path` |
| sha256.check | Verify a path against its SHA-256 hash file | `[String]$Path` |
| module.download | Copy the module package template to a given path, ready to be filled in | `[String]$Path` |
| module.pwe.move | Move an installed module-kind package into PWE's `mod/` directory | `[String]$Name` |
| module.delete | Delete a module from PWE's `mod/` directory | `[String]$Name` |
| module.list | List modules known to `ppm` | |
| module.import | Import a module by name (`Import-Module`) | `[String]$Name` |
| module.remove | Remove (`Remove-Module`) a currently imported module | `[String]$Name` |
| media.download | Download a media file from a repository to a local path | `[String]$Name; [String]$Path; [String]$Repo` |
| media.sync | Synchronize local media with a repository | `[String]$Repo` |
| media.get | Retrieve a media entry's metadata from a repository | `[String]$Name; [String]$Repo` |
| media.import | Import a local file as media into a repository. If the repository is a PWE WebServer URL, the file is relayed to that remote server's own `/api/v2/upload` route (`kind="media"`) | `[String]$Path; [String]$Repo` |
| configuration.get | Return the current `conf/ppm.yaml` content | |
| configuration.set | Overwrite `conf/ppm.yaml` with the given yaml/object | `[PSObject]$Yaml` |
| configuration.save | Save a backup copy of `conf/ppm.yaml` (as `ppm.yaml.save`) | |
| configuration.restore | Restore `conf/ppm.yaml` from its backup copy | |
| installed.get | List packages recorded as installed (reads `<install>/ppm/pkg/index.yaml`) | |
| installed.set | Overwrite the installed-package index | `[PSObject]$Yaml` |
| installed.test | Check whether a given package (and optionally version) is installed | `[String]$Name; [String]$Version` |
| installed.path | Set the local install directory used to store unpacked packages | `[String]$Path` |
| installed.sync | Reconcile the installed-package index with what's actually on disk | |
| repository.get | Get a single repository source's definition | `[String]$Name` |
| repository.list | List all configured repository sources | |
| repository.default.set | Set the default repository source | `[String]$Name` |
| repository.default.get | Get the current default repository source | |
| repository.new | Register a new repository source (local path, UNC share or PWE WebServer URL) | `[String]$Name; [String]$Path` |
| repository.remove | Unregister a repository source | `[String]$Name` |
| repository.sync | Synchronize (pull) a repository's index locally | `[String]$Name` |
| repository.enable | Mark a repository source as `active` | `[String]$Name` |
| repository.disable | Mark a repository source as `inactive` | `[String]$Name` |
| state.apply | Apply a declared "state" (desired-configuration bundle) to a target | `[String]$Name; $Data; [String]$Repo` |
| state.dry | Show what `state.apply` would change, without applying it | `[String]$Name; $Data; [String]$Repo` |
| state.status | Get the current status of an applied state | `[String]$Name; $Data; [String]$Repo` |
| state.call | Run a state's associated command against a given host | `[String]$Host; [String]$Command; [String]$Name; $Data; [String]$Repo` |
| state.import | Import a state definition from a yaml file. If the repository is a PWE WebServer URL, the file is relayed to that remote server's own `/api/v2/upload` route (`kind="state"`) | `[String]$Path; [String]$Repo` |
| state.remove | Remove a state definition | `[String]$Name; [String]$Repo` |
| state.list | List available states | `[String]$Name; [String]$Repo` |
| state.show | Show a state's content | `[String]$Name; [String]$Repo` |
| data.import | Import a data bundle from a yaml file into a repository. If the repository is a PWE WebServer URL, the file is relayed to that remote server's own `/api/v2/upload` route (`kind="data"`) | `[String]$Path; [String]$Repo` |
| data.remove | Remove a data bundle | `[String]$Name; [String]$Repo` |
| data.list | List available data bundles | `[String]$Name; [String]$Repo` |
| data.show | Show a data bundle's content | `[String]$Name; [String]$Repo` |
| role.add | Add a role (e.g. `ppm`, `pwe`) to the local configuration | `[String]$Name` |
| role.remove | Remove a role from the local configuration | `[String]$Name` |
| role.get | Get the currently configured role(s) | `[String]$Name` |
| role.test | Test whether a given role is active | `[String]$Name` |

# Full example

Here are the main steps to create, publish and install a package with `ppm` — see the [package tutorial](../tutorials/create-and-publish-a-package.md) for a complete walkthrough:

``` powershell
# scaffold a new standard package
ppm package.new @{Name="my-tool"; Path="."; Kind="standard"}

# pack it into my-tool.<version>.tgz
ppm package.pack @{Path="./my-tool"}

# publish it to a repository
ppm package.push @{Path="./my-tool"; Repo="ppmrepo"}

# install it on any machine that can see that repository
ppm package.install @{Name="my-tool"}

# check what's installed
ppm installed.get

# uninstall it
ppm package.uninstall @{Name="my-tool"}
```
