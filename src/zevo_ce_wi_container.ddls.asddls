@EndUserText.label: 'Work item container element'
@ObjectModel.query.implementedBy: 'ABAP:ZEVO_CL_WF_QUERY'
define custom entity ZEVO_CE_WI_CONTAINER
{
  key WorkitemId   : abap.numc(12);
  key ElementName  : abap.char(32);
      ElementValue : abap.string(0);
      _Workitem    : association to ZEVO_CE_WORKITEM on $projection.WorkitemId = _Workitem.WorkitemId;
}
