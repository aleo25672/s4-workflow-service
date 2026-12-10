CLASS lhc_definition DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR workflowdefinition RESULT result.
    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK workflowdefinition.
    METHODS startworkflow FOR MODIFY
      IMPORTING keys FOR ACTION workflowdefinition~startworkflow RESULT result.
ENDCLASS.

CLASS lhc_definition IMPLEMENTATION.
  METHOD get_instance_authorizations.
    DATA(lv_ok) = zevo_cl_wf_runtime=>can_attempt_start( ).
    LOOP AT keys INTO DATA(key).
      APPEND VALUE #(
        %tky = key-%tky
        %action-startworkflow = COND #(
          WHEN lv_ok = abap_true
          THEN if_abap_behv=>auth-allowed
          ELSE if_abap_behv=>auth-unauthorized ) ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD startworkflow.
    LOOP AT keys INTO DATA(key).
      DATA lt_elements TYPE zevo_cl_wf_runtime=>tt_element.
      CLEAR lt_elements.
      " The action parameter is flat on this system, so container lines are Name=Value text.
      SPLIT key-%param-containerelements AT |\n| INTO TABLE DATA(lt_lines).
      LOOP AT lt_lines INTO DATA(lv_line).
        lv_line = replace( val = lv_line sub = |\r| with = `` occ = 0 ).
        DATA(lv_sep) = find( val = lv_line sub = '=' ).
        IF lv_sep <= 0.
          CONTINUE.
        ENDIF.
        APPEND VALUE #(
          name = substring( val = lv_line off = 0 len = lv_sep )
          value = substring( val = lv_line off = lv_sep + 1 ) ) TO lt_elements.
      ENDLOOP.
      DATA(ls_out) = zevo_cl_wf_runtime=>start_workflow(
        iv_workflow   = key-workflowdefid
        iv_status     = key-objectstatus
        iv_valid_from = key-validfrom
        iv_valid_to   = key-validto
        iv_seqnr      = key-sequencenumber
        iv_subtype    = key-subtype
        iv_object_key = key-%param-businessobjkey
        iv_note       = key-%param-initiatornote
        it_elements   = lt_elements ).
      IF ls_out-ok = abap_false.
        APPEND VALUE #( %tky = key-%tky ) TO failed-workflowdefinition.
        APPEND VALUE #(
          %tky = key-%tky
          %msg = new_message(
            id = ls_out-msgid
            number = ls_out-msgno
            severity = if_abap_behv_message=>severity-error
            v1 = ls_out-msgv1
            v2 = ls_out-msgv2 ) ) TO reported-workflowdefinition.
        CONTINUE.
      ENDIF.
      APPEND VALUE #(
        %tky = key-%tky
        %param-newworkitemid = ls_out-wiid
        %param-message = ls_out-message ) TO result.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

CLASS lsc_save DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS finalize REDEFINITION.
    METHODS check_before_save REDEFINITION.
    METHODS save REDEFINITION.
    METHODS cleanup REDEFINITION.
    METHODS cleanup_finalize REDEFINITION.
ENDCLASS.

CLASS lsc_save IMPLEMENTATION.
  METHOD finalize.
  ENDMETHOD.
  METHOD check_before_save.
  ENDMETHOD.
  METHOD save.
    zevo_cl_wf_runtime=>on_save( ).
  ENDMETHOD.
  METHOD cleanup.
  ENDMETHOD.
  METHOD cleanup_finalize.
  ENDMETHOD.
ENDCLASS.
