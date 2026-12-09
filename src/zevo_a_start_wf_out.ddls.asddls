@EndUserText.label: 'Start workflow result'
define abstract entity ZEVO_A_START_WF_OUT
{
  NewWorkitemId : abap.numc(12);
  Message       : abap.char(220);
}
