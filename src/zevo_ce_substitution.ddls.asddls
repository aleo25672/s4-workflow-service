@EndUserText.label: 'Own workflow substitution'
@ObjectModel.query.implementedBy: 'ABAP:ZEVO_CL_SUBST_QUERY'
define root custom entity ZEVO_CE_SUBSTITUTION
{
  key SubstituteUser     : abap.char(12);
  key Profile            : abap.char(12);
  key ValidFrom          : abap.dats;
      ValidTo            : abap.dats;
      SubstituteFullName : abap.char(80);
      IsActive           : abap_boolean;
}
