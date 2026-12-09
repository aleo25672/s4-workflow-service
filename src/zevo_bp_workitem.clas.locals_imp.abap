CLASS lhc_workitem DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR workitem RESULT result.
    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK workitem.
    METHODS completedecision FOR MODIFY
      IMPORTING keys FOR ACTION workitem~completedecision RESULT result.
    METHODS reserveworkitem FOR MODIFY
      IMPORTING keys FOR ACTION workitem~reserveworkitem RESULT result.
    METHODS putbackworkitem FOR MODIFY
      IMPORTING keys FOR ACTION workitem~putbackworkitem RESULT result.
    METHODS forwardworkitem FOR MODIFY
      IMPORTING keys FOR ACTION workitem~forwardworkitem RESULT result.
ENDCLASS.

CLASS lhc_workitem IMPLEMENTATION.
  METHOD get_instance_authorizations.
    DATA(lv_auth) = COND #(
      WHEN zevo_cl_wf_runtime=>can_attempt_action( ) = abap_true
      THEN if_abap_behv=>auth-allowed
      ELSE if_abap_behv=>auth-unauthorized ).
    LOOP AT keys INTO DATA(key).
      APPEND VALUE #(
        %tky = key-%tky
        %action-completedecision = lv_auth
        %action-reserveworkitem = lv_auth
        %action-putbackworkitem = lv_auth
        %action-forwardworkitem = lv_auth ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD completedecision.
    LOOP AT keys INTO DATA(key).
      DATA(ls_out) = zevo_cl_wf_runtime=>complete_decision(
        iv_wiid = key-workitemid
        iv_key = key-%param-decisionkey
        iv_note = key-%param-decisionnote ).
      IF ls_out-ok = abap_false.
        APPEND VALUE #( %tky = key-%tky ) TO failed-workitem.
        APPEND VALUE #( %tky = key-%tky %msg = new_message(
          id = ls_out-msgid number = ls_out-msgno
          severity = if_abap_behv_message=>severity-error
          v1 = ls_out-msgv1 v2 = ls_out-msgv2 ) ) TO reported-workitem.
        CONTINUE.
      ENDIF.
      APPEND VALUE #( %tky = key-%tky %param-message = ls_out-message ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD reserveworkitem.
    LOOP AT keys INTO DATA(key).
      DATA(ls_out) = zevo_cl_wf_runtime=>reserve_workitem( key-workitemid ).
      IF ls_out-ok = abap_false.
        APPEND VALUE #( %tky = key-%tky ) TO failed-workitem.
        APPEND VALUE #( %tky = key-%tky %msg = new_message(
          id = ls_out-msgid number = ls_out-msgno
          severity = if_abap_behv_message=>severity-error
          v1 = ls_out-msgv1 v2 = ls_out-msgv2 ) ) TO reported-workitem.
        CONTINUE.
      ENDIF.
      APPEND VALUE #( %tky = key-%tky %param-message = ls_out-message ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD putbackworkitem.
    LOOP AT keys INTO DATA(key).
      DATA(ls_out) = zevo_cl_wf_runtime=>put_back_workitem( key-workitemid ).
      IF ls_out-ok = abap_false.
        APPEND VALUE #( %tky = key-%tky ) TO failed-workitem.
        APPEND VALUE #( %tky = key-%tky %msg = new_message(
          id = ls_out-msgid number = ls_out-msgno
          severity = if_abap_behv_message=>severity-error
          v1 = ls_out-msgv1 v2 = ls_out-msgv2 ) ) TO reported-workitem.
        CONTINUE.
      ENDIF.
      APPEND VALUE #( %tky = key-%tky %param-message = ls_out-message ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD forwardworkitem.
    LOOP AT keys INTO DATA(key).
      DATA(ls_out) = zevo_cl_wf_runtime=>forward_workitem(
        iv_wiid = key-workitemid
        iv_target = key-%param-targetuser
        iv_note = key-%param-forwardnote ).
      IF ls_out-ok = abap_false.
        APPEND VALUE #( %tky = key-%tky ) TO failed-workitem.
        APPEND VALUE #( %tky = key-%tky %msg = new_message(
          id = ls_out-msgid number = ls_out-msgno
          severity = if_abap_behv_message=>severity-error
          v1 = ls_out-msgv1 v2 = ls_out-msgv2 ) ) TO reported-workitem.
        CONTINUE.
      ENDIF.
      APPEND VALUE #( %tky = key-%tky %param-message = ls_out-message ) TO result.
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
