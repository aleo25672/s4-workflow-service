CLASS zevo_cl_wf_query DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.
ENDCLASS.


CLASS zevo_cl_wf_query IMPLEMENTATION.
  METHOD if_rap_query_provider~select.
    DATA(lv_entity) = to_upper( io_request->get_entity_id( ) ).
    IF lv_entity CS 'WI_CONTAINER'.
      zevo_cl_wf_runtime=>select_container(
        io_request  = io_request
        io_response = io_response ).
    ELSEIF lv_entity CS 'WI_ATTACHMENT'.
      zevo_cl_wf_runtime=>select_attachments(
        io_request  = io_request
        io_response = io_response ).
    ELSE.
      zevo_cl_wf_runtime=>select_workitems(
        io_request  = io_request
        io_response = io_response ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.
