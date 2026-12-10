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
