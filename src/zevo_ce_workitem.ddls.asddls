@EndUserText.label: 'SAP workflow work item'
@ObjectModel.query.implementedBy: 'ABAP:ZEVO_CL_WF_QUERY'
define root custom entity ZEVO_CE_WORKITEM
{
  key WorkitemId          : abap.numc(12);
      WorkflowDefId       : abap.char(12);
      TaskId              : abap.char(12);
      TaskTitle           : abap.char(120);
      Status              : abap.char(12);
      StatusText          : abap.char(30);
      Priority            : abap.numc(1);
      CreatedAt           : timestampl;
      DeadlineAt          : timestampl;
      IsOverdue           : abap_boolean;
      BusinessObjType     : abap.char(32);
      BusinessObjKey      : abap.char(70);
      CurrentAgent        : abap.char(12);
      DecisionOptionsJson : abap.string(0);
      _Container          : association [0..*] to ZEVO_CE_WI_CONTAINER
                              on $projection.WorkitemId = _Container.WorkitemId;
      _Attachments        : association [0..*] to ZEVO_CE_WI_ATTACHMENT
                              on $projection.WorkitemId = _Attachments.WorkitemId;
}
