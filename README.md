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

## Try the service

Replace `<host>` with the system host. Sign in as a user with `ZEVO_WF_TASK` or `ZEVO_WF_POWER`. The service root is:

```text
https://<host>/sap/opu/odata4/sap/zevo_sb_workflow_v4/srvd_a2x/sap/zevo_sd_workflow_ext/0001
```

```text
GET .../WorkflowDefinitions?$top=20&$select=WorkflowDefId,ObjectStatus,ValidFrom,ValidTo,SequenceNumber,Subtype,WorkflowName,IsTechnicallyStartable

GET .../WorkflowDefinitions?$filter=WorkflowDefId eq 'WS00800238' and ObjectStatus eq '1'

GET .../WorkflowDefinitions?$filter=IsTechnicallyStartable eq true

GET .../WorkflowDefinitions?$filter=ValidFrom ge 2020-01-01 and ValidTo le 9999-12-31

GET .../Workitems?$filter=Status eq 'READY'&$orderby=CreatedAt desc&$top=50

GET .../Workitems?$filter=IsOverdue eq true

GET .../Workitems?$filter=CreatedAt ge 2026-01-01T00:00:00Z&$select=WorkitemId,Status,TaskTitle,CurrentAgent,DeadlineAt

GET .../Workitems('000001234567')?$expand=_Container,_Attachments

GET .../Substitutions?$filter=IsActive eq true
```

`Status` accepts `WAITING`, `READY`, `SELECTED`, `STARTED`, `COMMITTED`, `COMPLETED`, `ERROR`, and `CANCELLED`. A work item key is the 12-digit work item id.

`StartWorkflow` is a bound action on one definition key. `CompleteDecision`, `ReserveWorkitem`, `PutBackWorkitem`, and `ForwardWorkitem` are bound actions on one work item.

```text
POST .../WorkflowDefinitions(WorkflowDefId='WS00800238',ObjectStatus='1',ValidFrom=2020-01-01,ValidTo=9999-12-31,SequenceNumber='001',Subtype='')/SAP__self.StartWorkflow
{"BusinessObjKey":"4500000001","InitiatorNote":"Started from the API","_Container":[{"ElementName":"RELEASECODE","ElementValue":"01"}]}

POST .../Workitems('000001234567')/SAP__self.ReserveWorkitem
{}

POST .../Workitems('000001234567')/SAP__self.CompleteDecision
{"DecisionKey":"0001","DecisionNote":"Approved"}

POST .../Workitems('000001234567')/SAP__self.ForwardWorkitem
{"TargetUser":"USER02","ForwardNote":"Please review"}

POST .../Workitems('000001234567')/SAP__self.PutBackWorkitem
{}
```

## Authorization

Authorization class `ZEVW`. Authorization object `ZEVO_WF`, field `ZEVO_ACT`:

| Role | Activity | Scope |
|---|---|---|
| `ZEVO_WF_TASK` | `TASK` | Own inbox and substitutions. |
| `ZEVO_WF_POWER` | `POWER` | Monitor work items and act on open items the user can see. |

Both roles also carry the workflow and service authorizations the runtime needs (`S_WF_WI`, `S_SERVICE`).

## Install in SAP

The objects in git are serialized for package `ZEVO_WORKFLOW_API`. In abapGit, link the repository to the package where this system should own them. In the system used for the first install, that package is `$EVOLVER_WKFS`. abapGit imports `src/` only. `README.md` and `doc/` stay in git.

Pull, and on the object list:

| Object | What to do |
|---|---|
| `PFCG ZEVO_WF_POWER`, `PFCG ZEVO_WF_TASK` | Leave unchecked. abapGit reports object type `PFCG` as not supported. Create these roles in PFCG after the pull. |
| `G4BA ZEVO_SB_WORKFLOW_V4` | Leave unchecked when the action is **Delete local object**. Publishing the binding creates this OData V4 service group. It is not in git. Deleting it removes the published endpoint, and the next publish creates it again. |
| `SUSH` ending in `HT` | Leave unchecked when the action is **Delete local object**. This is the authorization assignment for that service group. It is created locally and is not in git. |
| `MSAG ZEVO_WFM`, `SRVB ZEVO_SB_WORKFLOW_V4`, `SRVD ZEVO_SD_WORKFLOW_EXT`, `SUSC ZEVW` | Overwrite the local object when abapGit shows a difference. |

If the pull stops on `SUSC ZEVW` with message TK103 ("This syntax cannot be used for an object name"), create the class before the next pull. Transaction SU21 opens the list of authorization classes. Open the Create dropdown (the blank-page button) and choose Object Class. Class `ZEVW`, text `ZEVW workflow`, package of the linked repository. Pull again and overwrite `ZEVW`.

After a successful pull, activate the imported objects. Open service binding `ZEVO_SB_WORKFLOW_V4` in ADT and publish it. The binding is OData V4 and exposes service definition `ZEVO_SD_WORKFLOW_EXT`, version `0001`. Publishing creates the local `G4BA` service group and the `SUSH` assignment. Later pulls will offer to delete those two objects; leave them unchecked.

### Create the roles in PFCG

Do this after the pull, when authorization object `ZEVO_WF` and service binding `ZEVO_SB_WORKFLOW_V4` exist. Create `ZEVO_WF_TASK` first, then `ZEVO_WF_POWER`. The two roles are the same except the description and the value of `ZEVO_ACT`.

1. Start transaction PFCG. Enter the role name and choose **Create Single Role**.
2. On **Description**, enter the text from the table below and save.
3. Open the **Menu** tab. Choose the insert-node menu, then **Folder**, and name the folder `ZEVO workflow`.
4. Select that folder. Choose the insert-node menu, then **Authorization Default**. Choose **TADIR Service**. Object type `SRVB`, object name `ZEVO_SB_WORKFLOW_V4`. The node text is `ZEVO workflow OData V4`. Save the menu.
5. Open the **Authorizations** tab and choose **Change Authorization Data**. Accept the proposed profile name.
6. The menu step proposes `S_SERVICE`. Set `SRV_TYPE` to `HT` and `SRV_NAME` to `ZEVO_SB_WORKFLOW_V4`. `HT` is the service type for an OData V4 service group.
7. Choose **Manually** and add `ZEVO_WF`. Set `ZEVO_ACT` to `TASK` for `ZEVO_WF_TASK`, or to `POWER` for `ZEVO_WF_POWER`.
8. Choose **Manually** again and add `S_WF_WI`. Set `WI_TYPE` to `*` and `ACTVT` to `02` and `03`.
9. Choose **Generate**. The status on the Authorizations tab turns green.
10. Open the **User** tab, enter the users, and run **User comparison** so the generated profile is assigned.

| | `ZEVO_WF_TASK` | `ZEVO_WF_POWER` |
|---|---|---|
| Description | ZEVO workflow task user | ZEVO workflow power user |
| `ZEVO_WF` / `ZEVO_ACT` | `TASK` | `POWER` |

Assign `ZEVO_WF_TASK` to task users and `ZEVO_WF_POWER` to users who monitor and act on open work items. Both roles keep `S_WF_WI` and `S_SERVICE` as in steps 6 and 8. The files `src/zevo_wf_task.pfcg.xml` and `src/zevo_wf_power.pfcg.xml` are the same specification.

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
