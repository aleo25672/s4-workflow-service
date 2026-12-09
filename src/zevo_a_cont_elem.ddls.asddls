@EndUserText.label: 'Workflow container element'
define abstract entity ZEVO_A_CONT_ELEM
{
  key ElementName  : abap.char(32);
      ElementValue : abap.string(0);
      _Parent      : association to parent ZEVO_A_START_WF_IN;
}
