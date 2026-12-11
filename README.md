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

Replace `<host>` with the system host. `WorkflowDefinitions` and `StartWorkflow` need `ZEVO_WF_POWER`. The inbox and substitutions accept `ZEVO_WF_TASK` or `ZEVO_WF_POWER`.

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
| `ZEVO_WF_TASK` | `TASK` | Own inbox, substitutions, and work-item actions. |
| `ZEVO_WF_POWER` | `POWER` | `WorkflowDefinitions` and `StartWorkflow`. Also passes the task check. |

Both roles also carry the workflow and service authorizations the runtime needs (`S_WF_WI`, and `S_START` for the published service group).

## Install in SAP

The objects in git are serialized for package `ZEVO_WORKFLOW_API`. In abapGit, link the repository to the package where this system should own them. In the system used for the first install, that package is `$EVOLVER_WKFS`. abapGit imports `src/` only. `README.md` and `docs/` stay in git.

The roles are not in the repository. Create the authorization object before the runtime class is active, pull and publish the service, then create the roles. Pulling the class first locks the authorization field list.

| Step | What | Why this order |
|---|---|---|
| 1 | Domain, data element, authorization field, class `ZEVW`, object `ZEVO_WF` with field `ZEVO_ACT` | SU21 message 01 570 refuses field changes once `ZEVO_CL_WF_RUNTIME` is active. |
| 2 | Pull and activate the repository. Publish `ZEVO_SB_WORKFLOW_V4`. | Publishing creates service group `G4BA` `ZEVO_SB_WORKFLOW_V4`. |
| 3 | Create `ZEVO_WF_TASK`, then copy it to `ZEVO_WF_POWER`. | The task role needs the published service group for `S_START`. |

`SAP_ALL` does not contain `ZEVO_WF` until the profile is regenerated. Regeneration gives every `SAP_ALL` user full access. Real users still need the roles. Sign off and on again after user comparison or after regenerating `SAP_ALL`.

### 1. Authorization object, before the runtime class is active

Pull only these objects, then activate them:

| Object | Transaction if you create it by hand |
|---|---|
| `DOMA ZEVO_ACT` | SE11. Data type `CHAR`, length 10. Fixed values `TASK` (Own work items only) and `POWER` (Monitor and act on open items). |
| `DTEL ZEVO_ACT` | SE11. Domain `ZEVO_ACT`. |
| `AUTH ZEVO_ACT` | SU20. Authorization field `ZEVO_ACT`, data element `ZEVO_ACT`. |

In SU21, create object class `ZEVW` only when it is missing. abapGit often cannot create this class and reports TK103 ("This syntax cannot be used for an object name"). The same class then stays on the pull list as a new object. If SU21 says the class already exists, cancel. Keep the existing text.

From the SU21 selection screen, choose **Authorization Object** → **Create** on the menu bar. Searching class `ZEVW` returns no entries while the class has no objects, and **Continue** stays on the selection screen.

| Field | Value |
|---|---|
| Authorization object | `ZEVO_WF` |
| Text | `ZEVO workflow service activity` |
| Class | `ZEVW` |
| Package | Package linked in abapGit |
| ABAP language version | Standard ABAP |
| Authorization field | `ZEVO_ACT` |

The field column is the field name. `ZEVO_WF` in that cell is rejected. Save when the check says **No errors in object**. The short description of `ZEVO_ACT` is `ZEVO workflow activity`.

### 2. Pull, activate, and publish

If this system already has `ZEVO_SB_WORKFLOW_V4` as OData V4 - UI, unpublish that binding in ADT and delete it before the pull. abapGit keeps the old type when the binding already exists. A pull that creates the binding sets category `1`, which is OData V4 - Web API.

Pull the repository. On the object list:

| Object | What to do |
|---|---|
| `G4BA ZEVO_SB_WORKFLOW_V4` | Leave unchecked when the action is **Delete local object**. Publishing the binding creates this service group. It is not in git. Deleting it removes the published endpoint, and the next publish creates it again. |
| `SUSH` ending in `HT` | Leave unchecked when the action is **Delete local object**. This is the authorization assignment for that service group. It is created locally and is not in git. |
| `MSAG ZEVO_WFM`, `SRVB ZEVO_SB_WORKFLOW_V4`, `SRVD ZEVO_SD_WORKFLOW_EXT`, `SUSO ZEVO_WF` | Overwrite the local object when abapGit shows a difference. |
| `SUSC ZEVW` | Leave it if the class already exists and the pull cannot create it. Overwrite only when abapGit can import the class. |

Activate the imported objects. Open service binding `ZEVO_SB_WORKFLOW_V4` in ADT. Its binding type is **OData V4 - Web API**, and it exposes service definition `ZEVO_SD_WORKFLOW_EXT`, version `0001`. Choose **Publish**. Publishing creates the local `G4BA` service group and the `SUSH` assignment. Later pulls will offer to delete those two objects; leave them unchecked.

If ADT refuses to publish because the client is a customizing client, publish the group in transaction `/IWFND/V4_ADMIN`: select service group `ZEVO_SB_WORKFLOW_V4`, system alias `LOCAL`, and publish. Confirm in that transaction that service `ZEVO_SD_WORKFLOW_EXT` version `0001` is listed for repository `SRVD_A2X`.

The service root uses the service definition name, not the binding name twice:

```text
https://<host>/sap/opu/odata4/sap/zevo_sb_workflow_v4/srvd_a2x/sap/zevo_sd_workflow_ext/0001/
```

If the runtime class was activated before `ZEVO_ACT` was saved on the object, SU21 shows message 01 570, "Authorization object ZEVO_WF is used in programs", and the field list stays closed. Comment the `AUTHORITY-CHECK` line in `is_power` and the one in `is_task` of `ZEVO_CL_WF_RUNTIME`, activate, add `ZEVO_ACT`, save, then restore both lines and activate again.

### 3. Create the roles in PFCG

Build `ZEVO_WF_TASK` after the binding is published. Copy it to `ZEVO_WF_POWER` and change `ZEVO_ACT`.

#### Role ZEVO_WF_TASK

1. Start transaction PFCG. In **Role**, enter `ZEVO_WF_TASK`. Choose **Create Single Role**.
2. On **Description**, enter `ZEVO workflow task user`. Save.
3. Open the **Menu** tab. Select the role root. From the insert-node button, choose **Folder**. Folder name: `ZEVO workflow`. Enter.
4. Select the folder. From the same insert-node button, choose **Authorization Default**.
5. Set **Authorization Default** to **SAP Gateway OData V4 Backend Service Group & Assignments**. Program ID stays `R3TR` and object type stays `G4BA`. In the **TADIR Service** column, enter `ZEVO_SB_WORKFLOW_V4`. Continue. If that name is not offered, publish the binding and return to this popup.
6. Save the menu.
7. Open the **Authorizations** tab. Choose **Change Authorization Data**. Accept the proposed profile name. Profile names are limited to 12 characters.
8. Confirm the popup that reads the menu authorizations. That import adds `S_START`, not `S_SERVICE`.
9. `S_START` is complete when its three fields are green: `AUTHPGMID` `R3TR`, `AUTHOBJTYP` `G4BA`, `AUTHOBJNAM` `ZEVO_SB_WORKFLOW_V4`.
10. The toolbar **Edit** menu and the **Mass Changes** icon do not add an object. On the SAP window menu bar, choose **Edit** → **Insert Authorizations** → **Manual input**, or press `Ctrl+Shift+F9`. Enter `ZEVO_WF`. On `ZEVO_ACT`, select `TASK` (Own work items only). Do not choose **Full authorization**.
11. Press `Ctrl+Shift+F9` again. Enter `S_WF_WI`. Choose **Full authorization** for `WI_TYPE`, `TASK_CLASS`, and `WFACTVT`. This object has no `ACTVT` field. `WFACTVT` is the activity.
12. Choose **Generate** and save. The Authorizations light turns green.
13. Open the **User** tab. Enter the task users. Choose **User comparison**, then **Complete comparison**.

#### Role ZEVO_WF_POWER

1. In PFCG, enter `ZEVO_WF_TASK` and choose **Copy role**.
2. Target role: `ZEVO_WF_POWER`. Copy the menu and the authorizations. Leave the user list empty.
3. Open `ZEVO_WF_POWER`. On **Description**, set the text to `ZEVO workflow power user`. Save.
4. Open **Authorizations** → **Change Authorization Data**. Accept the new profile name. It is a different profile from the task role.
5. Open `ZEVO_WF` / `ZEVO_ACT`. Clear `TASK`. Select `POWER` (Monitor and act on open items). Leave `S_START` and `S_WF_WI` as copied.
6. Generate and save.
7. On the **User** tab, enter the users who call `WorkflowDefinitions` or `StartWorkflow`, and run **Complete comparison**.

| | `ZEVO_WF_TASK` | `ZEVO_WF_POWER` |
|---|---|---|
| Description | ZEVO workflow task user | ZEVO workflow power user |
| `ZEVO_WF` / `ZEVO_ACT` | `TASK` | `POWER` |
| `S_WF_WI` / `WI_TYPE` | `*` | `*` |
| `S_WF_WI` / `TASK_CLASS` | `*` | `*` |
| `S_WF_WI` / `WFACTVT` | `*` | `*` |
| `S_START` / `AUTHPGMID` | `R3TR` | `R3TR` |
| `S_START` / `AUTHOBJTYP` | `G4BA` | `G4BA` |
| `S_START` / `AUTHOBJNAM` | `ZEVO_SB_WORKFLOW_V4` | `ZEVO_SB_WORKFLOW_V4` |

`WorkflowDefinitions` and `StartWorkflow` require `ZEVO_WF_POWER`. Work items and substitutions accept either role. `POWER` also satisfies the task check, so a power user does not also need `ZEVO_WF_TASK`.

A definitions query that returns `"value": []` passed authorization. The list is read from `HRP1000` in the logon client: plan version `01`, object type `WS`, infotype `1000`, language of the user or English. An empty table in this client means there is no workflow template here. Templates are client-dependent.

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
