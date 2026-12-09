@EndUserText.label: 'SAP workflow definitions'
@ObjectModel.query.implementedBy: 'ABAP:ZEVO_CL_WF_DEF_QUERY'
define root custom entity ZEVO_CE_WF_DEFINITION
{
  key WorkflowDefId          : abap.char(12);
  key ObjectStatus           : abap.char(1);
  key ValidFrom              : abap.dats;
  key ValidTo                : abap.dats;
  key SequenceNumber         : abap.numc(3);
  key Subtype                : abap.char(4);
      WorkflowName           : abap.char(80);
      BusinessObjType        : abap.char(32);
      EventName              : abap.char(32);
      IsFlexibleWorkflow     : abap_boolean;
      ScenarioId             : abap.char(30);
      IsTechnicallyStartable : abap_boolean;
      ActiveInboxCount       : abap.int4;
      ReadyCount             : abap.int4;
      SelectedCount          : abap.int4;
      StartedCount           : abap.int4;
      ErrorCount             : abap.int4;
}
