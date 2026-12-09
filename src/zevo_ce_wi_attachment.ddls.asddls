@EndUserText.label: 'Work item attachment metadata'
@ObjectModel.query.implementedBy: 'ABAP:ZEVO_CL_WF_QUERY'
define custom entity ZEVO_CE_WI_ATTACHMENT
{
  key WorkitemId   : abap.numc(12);
  key AttachmentId : abap.char(40);
      FileName     : abap.char(120);
      MimeType     : abap.char(60);
      CreatedBy    : abap.char(12);
      CreatedAt    : timestampl;
      _Workitem    : association to ZEVO_CE_WORKITEM on $projection.WorkitemId = _Workitem.WorkitemId;
}
