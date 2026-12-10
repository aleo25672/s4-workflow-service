# ZEVO SAP Workflow OData V4 service

OData V4 adapter for SAP Business Workflow. Callers list workflow definitions, work items, and their own substitutions, and they start workflows or act on work items through one service. The SAP package is `ZEVO_WORKFLOW_API`.

Published binding: `ZEVO_SB_WORKFLOW_V4` (OData V4, A2X), service `ZEVO_SD_WORKFLOW_EXT`.

```text
/sap/opu/odata4/sap/zevo_sb_workflow_v4/srvd_a2x/sap/zevo_sd_workflow_ext/0001/
```

## API

| Entity | OData name | Operations |
|---|---|---|
| `ZEVO_CE_WF_DEFINITION` | `WorkflowDefinitions` | Query. Action `StartWorkflow`. |
| `ZEVO_CE_WORKITEM` | `Workitems` | Query, with container and attachment navigation. Actions `CompleteDecision`, `ReserveWorkitem`, `PutBackWorkitem`, `ForwardWorkitem`. |
| `ZEVO_CE_SUBSTITUTION` | `Substitutions` | Query, create, and delete the caller's own substitutions. |

A workflow definition is keyed by the HR record behind it: workflow id, object status, valid-from, valid-to, sequence number, and subtype. `StartWorkflow` must send that full key. `IsTechnicallyStartable` is true only for an active, currently valid classic workflow that is not event-linked and not a flexible workflow.

Work-item queries accept a `Status` equality filter. Without one, the list covers waiting, ready, selected, started, committed, completed, error, and cancelled dialog work items. Date filters also accept `GE`, `GT`, `LE`, `LT`, and `BT`.

## Authorization

Authorization class `ZEVW`. Authorization object `ZEVO_WF`, field `ZEVO_ACT`:

| Role | Activity | Scope |
|---|---|---|
| `ZEVO_WF_TASK` | `TASK` | Own inbox and substitutions. |
| `ZEVO_WF_POWER` | `POWER` | Monitor work items and act on open items the user can see. |

Both roles also carry the workflow and service authorizations the runtime needs (`S_WF_WI`, `S_SERVICE`).

## Install in SAP

Link this repository in abapGit to package `ZEVO_WORKFLOW_API` and pull `src/`. abapGit imports the package objects. It does not import `README.md` or `doc/`.

On the pull screen, leave `PFCG ZEVO_WF_POWER` and `PFCG ZEVO_WF_TASK` unchecked. abapGit reports object type `PFCG` as not supported, so those two roles are created in transaction PFCG after the pull. The files `src/zevo_wf_power.pfcg.xml` and `src/zevo_wf_task.pfcg.xml` are the specification for that step.

If the pull stops on authorization class `ZEVW` with message TK103, create the class first in transaction SU21: on the list of classes, open the Create dropdown and choose Object Class. Class `ZEVW`, text `ZEVW workflow`, package `ZEVO_WORKFLOW_API`. Pull again and allow abapGit to overwrite that local class.

After the pull, activate the imported objects. Open service binding `ZEVO_SB_WORKFLOW_V4` and publish it. The binding is OData V4 and exposes service definition `ZEVO_SD_WORKFLOW_EXT`, version `0001`.

### Create the roles

Create each role in PFCG as a single role. On the Menu tab, add an authorization default for TADIR object type `SRVB`, name `ZEVO_SB_WORKFLOW_V4`, under a folder named `ZEVO workflow`. On the Authorizations tab, maintain these objects and generate the profile.

| Authorization | `ZEVO_WF_TASK` | `ZEVO_WF_POWER` |
|---|---|---|
| Description | ZEVO workflow task user | ZEVO workflow power user |
| `ZEVO_WF` / `ZEVO_ACT` | `TASK` | `POWER` |
| `S_WF_WI` / `WI_TYPE` | `*` | `*` |
| `S_WF_WI` / `ACTVT` | `02` and `03` | `02` and `03` |
| `S_SERVICE` / `SRV_TYPE` | `HT` | `HT` |
| `S_SERVICE` / `SRV_NAME` | `ZEVO_SB_WORKFLOW_V4` | `ZEVO_SB_WORKFLOW_V4` |

`HT` is the service type for an OData V4 service group. Assign `ZEVO_WF_TASK` to task users and `ZEVO_WF_POWER` to users who monitor and act on open work items.

## Repository

`src/` is the [abapGit](https://docs.abapgit.org/) serialization of package `ZEVO_WORKFLOW_API`. Pull that folder into the SAP system. abapGit ignores `README.md` and the `doc/` folder, so those files stay in git and are not imported into the package.

| Path | Contents |
|---|---|
| `src/zevo_cl_wf_runtime.clas.abap` | Workflow API calls, authorization, and query filtering. |
| `src/zevo_bp_*.clas.abap` | Unmanaged RAP behavior for definitions, work items, and substitutions. |
| `src/zevo_ce_*.ddls.asddls` | Custom entities exposed by the service. |
| `src/zevo_sb_workflow_v4.srvb.xml` | Service binding. |
| `doc/ZEVO_SAP_Workflow_OData_V4_Integration_Guide-v6.docx` | Integration guide. |
| `doc/ZEVO_Workflow_OData_V4_Caller_Reference.docx` | Caller reference for request and response shapes. |
| `doc/zevo_workflow_catalog_seed.json` | Example workflow catalog (semantic names, not runtime data). |
| `doc/zevo_workflow_catalog_seed.csv` | Same catalog in CSV. |

Reads go through `ZEVO_CL_WF_DEF_QUERY`, `ZEVO_CL_WF_QUERY`, and `ZEVO_CL_SUBST_QUERY`. Those classes delegate to `ZEVO_CL_WF_RUNTIME`.
