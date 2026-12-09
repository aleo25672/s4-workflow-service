@EndUserText.label: 'Start workflow input'
define root abstract entity ZEVO_A_START_WF_IN
{
  BusinessObjKey : abap.char(70);
  InitiatorNote  : abap.string(0);
  _Container     : composition [0..*] of ZEVO_A_CONT_ELEM;
}
