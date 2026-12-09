CLASS lhc_substitution DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR substitution RESULT result.
    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK substitution.
    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE substitution.
    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE substitution.
ENDCLASS.

CLASS lhc_substitution IMPLEMENTATION.
  METHOD get_instance_authorizations.
    DATA(lv_auth) = COND #(
      WHEN zevo_cl_wf_runtime=>can_attempt_action( ) = abap_true
      THEN if_abap_behv=>auth-allowed
      ELSE if_abap_behv=>auth-unauthorized ).
    LOOP AT keys INTO DATA(key).
      APPEND VALUE #( %tky = key-%tky %delete = lv_auth ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD create.
    LOOP AT entities INTO DATA(entity).
      DATA(ls_out) = zevo_cl_wf_runtime=>create_substitution(
        iv_substitute = entity-substituteuser
        iv_profile = entity-profile
        iv_valid_from = entity-validfrom
        iv_valid_to = entity-validto
        iv_active = entity-isactive ).
      IF ls_out-ok = abap_false.
        APPEND VALUE #( %cid = entity-%cid ) TO failed-substitution.
        APPEND VALUE #(
          %cid = entity-%cid
          %msg = new_message(
            id = ls_out-msgid
            number = ls_out-msgno
            severity = if_abap_behv_message=>severity-error
            v1 = ls_out-msgv1
            v2 = ls_out-msgv2 ) ) TO reported-substitution.
        CONTINUE.
      ENDIF.
      APPEND VALUE #(
        %cid = entity-%cid
        %key-substituteuser = to_upper( condense( |{ entity-substituteuser }| ) )
        %key-profile = to_upper( condense( |{ entity-profile }| ) )
        %key-validfrom = entity-validfrom ) TO mapped-substitution.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
    LOOP AT keys INTO DATA(key).
      DATA(ls_out) = zevo_cl_wf_runtime=>delete_substitution(
        iv_substitute = key-substituteuser
        iv_profile = key-profile
        iv_valid_from = key-validfrom ).
      IF ls_out-ok = abap_false.
        APPEND VALUE #( %tky = key-%tky ) TO failed-substitution.
        APPEND VALUE #(
          %tky = key-%tky
          %msg = new_message(
            id = ls_out-msgid
            number = ls_out-msgno
            severity = if_abap_behv_message=>severity-error
            v1 = ls_out-msgv1
            v2 = ls_out-msgv2 ) ) TO reported-substitution.
      ENDIF.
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
