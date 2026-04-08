# Introduction
PWE has some helpers to manage remote jobs. Thoses functions are used when running DAG functions.

# SSH

## Prerequisites

Before doing any job action, you must ensure that you have SSH hosts registered and remote sessions created.

## Full Example

Here are the main steps manipulate remote jobs with PWE : 
- start a job on a specific Session ID (SID): 
``` powershell
pwe job.start @{SID="MY_SSH_HOST-0"; JID="MY_JOB_NAME"; ScriptBlock={ipconfig}}
```
- start a job in the first available Session for a given hostname : 
``` powershell
pwe job.loadbalance @{hostname="MY_SSH_HOST"; JID="MY_JOB_NAME"; ScriptBlock={ipconfig}}
```
- get a job status and result : 
``` powershell
pwe job.get @{JID="MY_JOB_NAME"}
```
- stop a job : 
``` powershell
pwe job.stop @{JID="MY_JOB_NAME"}
```
- remove a job : 
``` powershell
pwe job.remove @{JID="MY_JOB_NAME"}
```