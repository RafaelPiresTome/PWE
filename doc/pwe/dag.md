# Introduction
A DAG (Directed Acyclic Graphs) is a workflow of tasks/jobs running with dependencies or in parallel.

With PWE, it is possible to define such a workflow using a yaml file like this : 
``` yaml
global:
  name: MY_DAG_NAME
  hosts:
  - host_name_1.domain
  - host_name_2.domain
list:
- hostname: localhost
  command: |
    ipconfig
  dependencies:
  jid: task1
- hostname: host_name_1.domain
  command:  |
    . "$PSHOME/profile.ps1"
    pwe server.status
  dependencies:
  - task1
  jid: task2
...
```

The "global" main key contains main data for the yaml file : 
- The name of the DAG within "name" key.
- The SSH host sessions to open with the provided list within "hosts" key.

The "list" main key contains all jobs. A job is composed of : 
- A job ID ("jid" key)
- A hostname ("hostname" key)
- The associated command ("command" key)
- A list of dependencies ("dependencies" key)

When a DAG starts, event jobs are created for each jobs in order to control and make sure every predecessor job is finished successfully before running the actual.

# Prerequisites

Before starting a DAG, all hosts should be registered within PWE SSH hosts.

# Full Example 

Here are the main steps to manipulate DAGs : 
- to upload dag file into the main dag folder : 
``` powershell
pwe dag.upload @{path="/path/to/dag/file"}
```
- list all available DAGs : 
``` powershell
pwe dag.list
```
- get a DAG yaml file as powershell object : 
``` powershell
pwe dag.get @{name="MY_DAG_NAME"}
```
- import a DAG (to import the yaml file within $pwe.dag) : 
``` powershell
pwe dag.import @{name="MY_DAG_NAME"}
```
- initialize a DAG (to create all SSH sessions to run the DAG) : 
``` powershell
pwe dag.init @{name="MY_DAG_NAME"}
```
- start the DAG (from that point, no other DAGs can be runned, until this one finishes on its own or is stopped manually - see below): 
``` powershell
pwe dag.start @{name="MY_DAG_NAME"}
```
- get DAG status : 
``` powershell
pwe dag.status @{name="MY_DAG_NAME"}
```
- restart the DAG : 
``` powershell
pwe dag.restart @{name="MY_DAG_NAME"}
```
- retry a DAG job : 
``` powershell
pwe dag.retry @{name="MY_DAG_NAME"; jid="task1"}
```
- retry all DAG child jobs from a parent job : 
``` powershell
pwe dag.retry @{name="MY_DAG_NAME"; jid="task1"; kind ="recurse"}
```
- save a DAG (writes a timestamped result file under `PWE/store/pwe/dag/MY_DAG_NAME/`, one per run - this is history, never the DAG's definition) : 
``` powershell
pwe dag.save @{name="MY_DAG_NAME"}
```
This also happens **automatically**: once every task has reached a final state (no job left `Running`/`NotStarted`), the DAG saves itself and releases the lock without needing `dag.stop` - useful to know if you're scripting around DAG runs.
- stop the DAG (now another DAG can be runned) : 
``` powershell
pwe dag.stop @{name="MY_DAG_NAME"}
```
- remove the DAG : 
``` powershell
pwe dag.remove @{name="MY_DAG_NAME"}
```
This stops any of its jobs still running, removes its schedule if it has one (see below), and **deletes** `repo/pwe/dag/MY_DAG_NAME.yaml` - there is no confirmation at the CLI level, unlike the `pws` web page which asks before calling this.

# Per-task logs

Every task's output (and errors) is captured when the job finishes and written via `Write-PWELog`/`Out-PWELog` to `store/pwe/log/dag-MY_DAG_NAME-<jid>.log` - one file per task instance. A retried task (`dag.retry`) appends to the same file, so a task's log keeps the history of all its attempts. From the `pws` web page, the "Detail / Suivi" tab has a "Log" button per task that tails this file live.

# Scheduling

A DAG can be triggered automatically on a cron schedule instead of manually, using Pode's native scheduler under the hood (`store/pwe/dag/schedules.yaml` holds the configuration, reloaded into the running `pws` server on every restart):
``` powershell
pwe dag.schedule.add @{Name="MY_DAG_NAME"; Cron="0 6 * * *"}
pwe dag.schedule.list
pwe dag.schedule.remove @{Name="MY_DAG_NAME"}
```
The `pws` web page's "Planification" tab manages the same thing, and additionally registers/unregisters the live Pode schedule immediately (no restart needed to take effect there).
