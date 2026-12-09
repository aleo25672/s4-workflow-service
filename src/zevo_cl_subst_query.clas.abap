CLASS zevo_cl_subst_query DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.
ENDCLASS.


CLASS zevo_cl_subst_query IMPLEMENTATION.
  METHOD if_rap_query_provider~select.
    zevo_cl_wf_runtime=>select_substitutions(
      io_request  = io_request
      io_response = io_response ).
  ENDMETHOD.
ENDCLASS.
