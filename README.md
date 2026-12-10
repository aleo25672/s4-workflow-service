# ZEVO SAP Workflow OData V4 service

OData V4 adapter for SAP Business Workflow. Callers list workflow definitions, work items, and their own substitutions, and they start workflows or act on work items through one service. The SAP package is `ZEVO_WORKFLOW_API`.

Published binding: `ZEVO_SB_WORKFLOW_V4`, service `ZEVO_SD_WORKFLOW_EXT` version `0001`. The binding is OData V4 - Web API, so the service root uses `srvd_a2x`.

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

Replace `<host>` with the system host. Sign in as a user with `ZEVO_WF_TASK` or `ZEVO_WF_POWER`.

The repository segment in the URL follows the binding type in ADT:

| Binding type in ADT | Repository in the URL |
|---|---|
| OData V4 - UI | `srvd` |
| OData V4 - Web API | `srvd_a2x` |

The binding publishes as **OData V4 - Web API**. Use:

```text
https://<host>/sap/opu/odata4/sap/zevo_sb_workflow_v4/srvd_a2x/sap/zevo_sd_workflow_ext/0001
```

Transaction `/IWFND/V4_ADMIN` shows which repository is assigned: open group `ZEVO_SB_WORKFLOW_V4` and read its services. `SRVD_A2X` is the Web API repository. `SRVD` is the UI repository.

These two responses are configuration errors, solved by publishing the matching binding:

| Message | Meaning |
|---|---|
| `/IWBEP/CM_V4_COS/014` Service group `ZEVO_SB_WORKFLOW_V4` not published | Publish the binding in ADT, or publish the group in `/IWFND/V4_ADMIN` with system alias `LOCAL`. |
| `/IWBEP/CM_V4_COS/136` Service `ZEVO_SD_WORKFLOW_EXT` repository `SRVD_A2X` is not assigned to the group | The group is still the old UI publication. Unpublish it, delete the binding, pull again, and publish the Web API binding. |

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
{"BusinessObjKey":"4500000001","InitiatorNote":"Started from the API","ContainerElements":"RELEASECODE=01"}

POST .../Workitems('000001234567')/SAP__self.ReserveWorkitem
{}

POST .../Workitems('000001234567')/SAP__self.CompleteDecision
{"DecisionKey":"0001","DecisionNote":"Approved"}

POST .../Workitems('000001234567')/SAP__self.ForwardWorkitem
{"TargetUser":"USER02","ForwardNote":"Please review"}

POST .../Workitems('000001234567')/SAP__self.PutBackWorkitem
{}
```

`ContainerElements` is one `ElementName=ElementValue` pair per line. Put a real newline between pairs when you send more than one.

## Authorization

Authorization class `ZEVW`. Authorization object `ZEVO_WF`, field `ZEVO_ACT`:

| Role | Activity | Scope |
|---|---|---|
| `ZEVO_WF_TASK` | `TASK` | Own inbox and substitutions. |
| `ZEVO_WF_POWER` | `POWER` | Monitor work items and act on open items the user can see. |

Both roles also carry the workflow and service authorizations the runtime needs (`S_WF_WI`, `S_SERVICE`).

## Install in SAP

The objects in git are serialized for package `ZEVO_WORKFLOW_API`. In abapGit, link the repository to the package where this system should own them. In the system used for the first install, that package is `$EVOLVER_WKFS`. abapGit imports `src/` only. `README.md` and `docs/` stay in git.

Pull, and on the object list:

| Object | What to do |
|---|---|
| `G4BA ZEVO_SB_WORKFLOW_V4` | Leave unchecked when the action is **Delete local object**. Publishing the binding creates this OData V4 service group. It is not in git. Deleting it removes the published endpoint, and the next publish creates it again. |
| `SUSH` ending in `HT` | Leave unchecked when the action is **Delete local object**. This is the authorization assignment for that service group. It is created locally and is not in git. |
| `MSAG ZEVO_WFM`, `SRVB ZEVO_SB_WORKFLOW_V4`, `SRVD ZEVO_SD_WORKFLOW_EXT`, `SUSC ZEVW` | Overwrite the local object when abapGit shows a difference. |

If the pull stops on `SUSC ZEVW` with message TK103 ("This syntax cannot be used for an object name"), create the class before the next pull. Transaction SU21 opens the list of authorization classes. Open the Create dropdown (the blank-page button) and choose Object Class. Class `ZEVW`, text `ZEVW workflow`, package of the linked repository. Pull again and overwrite `ZEVW`.

If this system already has `ZEVO_SB_WORKFLOW_V4` as OData V4 - UI, delete that binding before the pull. In ADT, unpublish it, then delete the binding. abapGit keeps the old type when the binding already exists. A pull that creates the binding sets category `1`, which is OData V4 - Web API.

After a successful pull, activate the imported objects. Open service binding `ZEVO_SB_WORKFLOW_V4` in ADT. Its binding type is **OData V4 - Web API**, and it exposes service definition `ZEVO_SD_WORKFLOW_EXT`, version `0001`. Choose **Publish**. Publishing creates the local `G4BA` service group and the `SUSH` assignment. Later pulls will offer to delete those two objects; leave them unchecked.

If ADT refuses to publish because the client is a customizing client, publish the group in transaction `/IWFND/V4_ADMIN`: select service group `ZEVO_SB_WORKFLOW_V4`, system alias `LOCAL`, and publish. Confirm in that transaction that service `ZEVO_SD_WORKFLOW_EXT` version `0001` is listed for repository `SRVD_A2X`.

### Create the roles in PFCG

The roles are not in the repository. Create them manually in transaction PFCG after the pull, when authorization object `ZEVO_WF` and service binding `ZEVO_SB_WORKFLOW_V4` exist. Build `ZEVO_WF_TASK` in full, then copy it to `ZEVO_WF_POWER` and change one field.

#### Role ZEVO_WF_TASK

1. Start transaction PFCG. In **Role**, enter `ZEVO_WF_TASK`. Choose **Create Single Role**.
2. The **Description** tab opens. In **Description**, enter `ZEVO workflow task user`. Save. If a customizing request is requested, use the request for this client.
3. Open the **Menu** tab. Select the role root. From the insert-node button, choose **Folder**. Folder name: `ZEVO workflow`. Enter.
4. Select the folder `ZEVO workflow`. From the same insert-node button, choose **Authorization Default**.
5. In the authorization-default popup, choose **TADIR Service**. Object type `SRVB`. Object name `ZEVO_SB_WORKFLOW_V4`. Continue.
6. The new menu node is the service binding. Set its text to `ZEVO workflow OData V4` if the default text is empty. Save the menu.
7. Open the **Authorizations** tab. Choose **Change Authorization Data**. On the profile-name popup, accept the proposed profile name and continue. Profile names are limited to 12 characters; the proposal is the one to keep.
8. If a popup asks to import the menu authorizations, confirm. That import adds `S_SERVICE`.
9. Open `S_SERVICE`. Set `SRV_TYPE` to `HT` and `SRV_NAME` to `ZEVO_SB_WORKFLOW_V4`. `HT` is the service type of an OData V4 service group. Save the field values.
10. If `S_SERVICE` is absent, choose **Manually**, enter object `S_SERVICE`, and maintain the two fields as in the previous step.
11. Choose **Manually**, enter object `ZEVO_WF`, and continue. In the authorization tree the object sits under class `ZEVW`. Open field `ZEVO_ACT` and enter `TASK`. The field has fixed values `TASK` and `POWER`; F4 lists them.
12. Choose **Manually**, enter object `S_WF_WI`, and continue. Open `WI_TYPE` and enter `*`. Open `ACTVT` and select `02` (Change) and `03` (Display).
13. Choose **Generate**. Confirm the profile name. The Authorizations tab status turns green. Save.
14. Open the **User** tab. Enter the task users. Choose **User comparison**, then **Complete comparison**. The generated profile is written to those users.

#### Role ZEVO_WF_POWER

1. In PFCG, enter `ZEVO_WF_TASK` and choose **Copy role**.
2. Target role: `ZEVO_WF_POWER`. Copy the menu, authorizations, and users only if the same people should have both roles. For a separate power-user list, copy the menu and authorizations and leave the user list empty.
3. Open `ZEVO_WF_POWER` in change mode. On **Description**, set the text to `ZEVO workflow power user`. Save.
4. Open **Authorizations** → **Change Authorization Data**. Open `ZEVO_WF` / `ZEVO_ACT` and replace `TASK` with `POWER`. Leave `S_SERVICE` and `S_WF_WI` as they were copied.
5. Choose **Generate** and save.
6. On the **User** tab, enter the power users and run **Complete comparison** again.

| | `ZEVO_WF_TASK` | `ZEVO_WF_POWER` |
|---|---|---|
| Description | ZEVO workflow task user | ZEVO workflow power user |
| `ZEVO_WF` / `ZEVO_ACT` | `TASK` | `POWER` |
| `S_WF_WI` / `WI_TYPE` | `*` | `*` |
| `S_WF_WI` / `ACTVT` | `02` and `03` | `02` and `03` |
| `S_SERVICE` / `SRV_TYPE` | `HT` | `HT` |
| `S_SERVICE` / `SRV_NAME` | `ZEVO_SB_WORKFLOW_V4` | `ZEVO_SB_WORKFLOW_V4` |

Assign `ZEVO_WF_TASK` to task users and `ZEVO_WF_POWER` to users who monitor and act on open work items. A user who should do both needs both roles.

## Repository

`src/` is the [abapGit](https://docs.abapgit.org/) serialization of package `ZEVO_WORKFLOW_API`. Pull that folder into the SAP system. abapGit ignores `README.md` and the `docs/` folder, so those files stay in git and are not imported into the package.

| Path | Contents |
|---|---|
| `src/zevo_cl_wf_runtime.clas.abap` | Workflow API calls, authorization, and query filtering. |
| `src/zevo_bp_*.clas.abap` | Unmanaged RAP behavior for definitions, work items, and substitutions. |
| `src/zevo_ce_*.ddls.asddls` | Custom entities exposed by the service. |
| `src/zevo_sb_workflow_v4.srvb.xml` | Service binding. |
| `docs/ZEVO_SAP_Workflow_OData_V4_Integration_Guide-v6.docx` | Integration guide. |
| `docs/ZEVO_Workflow_OData_V4_Caller_Reference.docx` | Caller reference for request and response shapes. |
| `docs/zevo_workflow_catalog_seed.json` | Example workflow catalog (semantic names, not runtime data). |
| `docs/zevo_workflow_catalog_seed.csv` | Same catalog in CSV. |

Reads go through `ZEVO_CL_WF_DEF_QUERY`, `ZEVO_CL_WF_QUERY`, and `ZEVO_CL_SUBST_QUERY`. Those classes delegate to `ZEVO_CL_WF_RUNTIME`.
