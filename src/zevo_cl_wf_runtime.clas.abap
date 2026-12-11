CLASS zevo_cl_wf_runtime DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.
    TYPES:
      BEGIN OF ty_element,
        name  TYPE string,
        value TYPE string,
      END OF ty_element,
      tt_element TYPE STANDARD TABLE OF ty_element WITH EMPTY KEY,
      BEGIN OF ty_outcome,
        ok      TYPE abap_bool,
        msgid   TYPE symsgid,
        msgno   TYPE symsgno,
        msgv1   TYPE symsgv,
        msgv2   TYPE symsgv,
        message TYPE c LENGTH 220,
        wiid    TYPE sww_wiid,
      END OF ty_outcome.

    CLASS-METHODS select_definitions
      IMPORTING
        io_request  TYPE REF TO if_rap_query_request
        io_response TYPE REF TO if_rap_query_response
      RAISING
        cx_rap_query_provider.

    CLASS-METHODS select_workitems
      IMPORTING
        io_request  TYPE REF TO if_rap_query_request
        io_response TYPE REF TO if_rap_query_response
      RAISING
        cx_rap_query_provider.

    CLASS-METHODS select_container
      IMPORTING
        io_request  TYPE REF TO if_rap_query_request
        io_response TYPE REF TO if_rap_query_response
      RAISING
        cx_rap_query_provider.

    CLASS-METHODS select_attachments
      IMPORTING
        io_request  TYPE REF TO if_rap_query_request
        io_response TYPE REF TO if_rap_query_response
      RAISING
        cx_rap_query_provider.

    CLASS-METHODS select_substitutions
      IMPORTING
        io_request  TYPE REF TO if_rap_query_request
        io_response TYPE REF TO if_rap_query_response
      RAISING
        cx_rap_query_provider.

    CLASS-METHODS can_attempt_action
      RETURNING
        VALUE(rv_yes) TYPE abap_bool.

    CLASS-METHODS can_attempt_start
      RETURNING
        VALUE(rv_yes) TYPE abap_bool.

    CLASS-METHODS start_workflow
      IMPORTING
        iv_workflow   TYPE zevo_ce_wf_definition-workflowdefid
        iv_status     TYPE zevo_ce_wf_definition-objectstatus
        iv_valid_from TYPE zevo_ce_wf_definition-validfrom
        iv_valid_to   TYPE zevo_ce_wf_definition-validto
        iv_seqnr      TYPE zevo_ce_wf_definition-sequencenumber
        iv_subtype    TYPE zevo_ce_wf_definition-subtype
        iv_object_key TYPE zevo_a_start_wf_in-businessobjkey
        iv_note       TYPE string
        it_elements   TYPE tt_element
      RETURNING
        VALUE(rs_out) TYPE ty_outcome.

    CLASS-METHODS complete_decision
      IMPORTING
        iv_wiid TYPE sww_wiid
        iv_key  TYPE zevo_a_decision_in-decisionkey
        iv_note TYPE string
      RETURNING
        VALUE(rs_out) TYPE ty_outcome.

    CLASS-METHODS reserve_workitem
      IMPORTING
        iv_wiid       TYPE sww_wiid
      RETURNING
        VALUE(rs_out) TYPE ty_outcome.

    CLASS-METHODS put_back_workitem
      IMPORTING
        iv_wiid       TYPE sww_wiid
      RETURNING
        VALUE(rs_out) TYPE ty_outcome.

    CLASS-METHODS forward_workitem
      IMPORTING
        iv_wiid   TYPE sww_wiid
        iv_target TYPE zevo_a_forward_in-targetuser
        iv_note   TYPE string
      RETURNING
        VALUE(rs_out) TYPE ty_outcome.

    CLASS-METHODS create_substitution
      IMPORTING
        iv_substitute TYPE zevo_ce_substitution-substituteuser
        iv_profile    TYPE zevo_ce_substitution-profile
        iv_valid_from TYPE dats
        iv_valid_to   TYPE dats
        iv_active     TYPE abap_bool
      RETURNING
        VALUE(rs_out) TYPE ty_outcome.

    CLASS-METHODS delete_substitution
      IMPORTING
        iv_substitute TYPE zevo_ce_substitution-substituteuser
        iv_profile    TYPE zevo_ce_substitution-profile
        iv_valid_from TYPE dats
      RETURNING
        VALUE(rs_out) TYPE ty_outcome.

    " RAP builds the action result before the save phase, so the WAPI call
    " that must return a work item id runs in the action with DO_COMMIT space.
    " on_save is the only place that may later own that call.
    CLASS-METHODS on_save.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_range,
        sign   TYPE c LENGTH 1,
        option TYPE c LENGTH 2,
        low    TYPE string,
        high   TYPE string,
      END OF ty_range,
      tt_range TYPE STANDARD TABLE OF ty_range WITH EMPTY KEY,
      BEGIN OF ty_named,
        name  TYPE string,
        range TYPE tt_range,
      END OF ty_named,
      tt_named TYPE STANDARD TABLE OF ty_named WITH EMPTY KEY,
      tt_names TYPE STANDARD TABLE OF string WITH EMPTY KEY,
      BEGIN OF ty_link,
        wf    TYPE zevo_ce_wf_definition-workflowdefid,
        obj   TYPE zevo_ce_wf_definition-businessobjtype,
        event TYPE zevo_ce_wf_definition-eventname,
      END OF ty_link,
      BEGIN OF ty_count,
        wf       TYPE zevo_ce_wf_definition-workflowdefid,
        ready    TYPE i,
        selected TYPE i,
        started  TYPE i,
        error    TYPE i,
        mine     TYPE i,
      END OF ty_count,
      tt_wiid TYPE HASHED TABLE OF sww_wiid WITH UNIQUE KEY table_line,
      tt_definition TYPE STANDARD TABLE OF zevo_ce_wf_definition WITH EMPTY KEY,
      tt_workitem TYPE STANDARD TABLE OF zevo_ce_workitem WITH EMPTY KEY,
      tt_substitution TYPE STANDARD TABLE OF zevo_ce_substitution WITH EMPTY KEY,
      BEGIN OF ty_open_wi,
        wi_id   TYPE sww_wiid,
        wi_stat TYPE swwwihead-wi_stat,
      END OF ty_open_wi,
      tt_open_wi TYPE STANDARD TABLE OF ty_open_wi WITH EMPTY KEY.

    CONSTANTS:
      c_max_top   TYPE i VALUE 100,
      c_max_value TYPE i VALUE 255,
      c_max_note  TYPE i VALUE 2000.

    CLASS-DATA mt_personal TYPE tt_wiid.
    CLASS-DATA mv_personal TYPE abap_bool.
    CLASS-DATA mt_header TYPE HASHED TABLE OF swwwihead WITH UNIQUE KEY wi_id.
    CLASS-DATA mv_flex_ready TYPE abap_bool.
    CLASS-DATA mv_flex_tab TYPE string.
    CLASS-DATA mv_flex_col TYPE string.

    CLASS-METHODS reset.
    CLASS-METHODS is_power
      RETURNING VALUE(rv_yes) TYPE abap_bool.
    CLASS-METHODS is_task
      RETURNING VALUE(rv_yes) TYPE abap_bool.
    CLASS-METHODS require
      IMPORTING iv_power TYPE abap_bool DEFAULT abap_false
      RAISING   zcx_zevo_wf.
    CLASS-METHODS log_event
      IMPORTING
        iv_code TYPE string
        iv_id   TYPE string.
    CLASS-METHODS fail
      IMPORTING
        iv_msgno      TYPE symsgno
        iv_v1         TYPE string OPTIONAL
        iv_v2         TYPE string OPTIONAL
      RETURNING
        VALUE(rs_out) TYPE ty_outcome.
    CLASS-METHODS done
      IMPORTING
        iv_msgno      TYPE symsgno
        iv_v1         TYPE string OPTIONAL
        iv_wiid       TYPE sww_wiid OPTIONAL
      RETURNING
        VALUE(rs_out) TYPE ty_outcome.
    CLASS-METHODS names
      IMPORTING
        it_names      TYPE tt_names
      RETURNING
        VALUE(rt_out) TYPE tt_names.
    CLASS-METHODS filters_of
      IMPORTING
        io_request     TYPE REF TO if_rap_query_request
      RETURNING
        VALUE(rt_out)  TYPE tt_named
      RAISING
        zcx_zevo_wf.
    CLASS-METHODS apply_query
      IMPORTING
        io_request TYPE REF TO if_rap_query_request
        it_allowed TYPE tt_names
      EXPORTING
        ev_skip    TYPE i
        ev_top     TYPE i
      CHANGING
        ct_rows    TYPE STANDARD TABLE
      RAISING
        zcx_zevo_wf.
    CLASS-METHODS slice
      IMPORTING
        iv_skip TYPE i
        iv_top  TYPE i
      CHANGING
        ct_rows TYPE STANDARD TABLE.
    CLASS-METHODS field_used
      IMPORTING
        iv_name       TYPE string
        io_request    TYPE REF TO if_rap_query_request
      RETURNING
        VALUE(rv_yes) TYPE abap_bool.
    CLASS-METHODS requested
      IMPORTING
        iv_name       TYPE string
        io_request    TYPE REF TO if_rap_query_request
      RETURNING
        VALUE(rv_yes) TYPE abap_bool.
    CLASS-METHODS canon
      IMPORTING
        iv_value      TYPE string
        iv_kind       TYPE c
      RETURNING
        VALUE(rv_out) TYPE string.
    CLASS-METHODS keep_row
      IMPORTING
        is_row        TYPE any
        it_filters    TYPE tt_named
      RETURNING
        VALUE(rv_yes) TYPE abap_bool
      RAISING
        zcx_zevo_wf.
    CLASS-METHODS load_personal.
    CLASS-METHODS in_personal
      IMPORTING iv_wiid TYPE sww_wiid
      RETURNING VALUE(rv_yes) TYPE abap_bool.
    CLASS-METHODS header_of
      IMPORTING iv_wiid TYPE sww_wiid
      RETURNING VALUE(rs_head) TYPE swwwihead.
    CLASS-METHODS workflow_of
      IMPORTING iv_wiid TYPE sww_wiid
      RETURNING VALUE(rv_wf) TYPE zevo_ce_wf_definition-workflowdefid.
    CLASS-METHODS as_wiid
      IMPORTING iv_raw TYPE clike
      RETURNING VALUE(rv_id) TYPE sww_wiid.
    CLASS-METHODS as_stamp
      IMPORTING
        iv_date TYPE dats
        iv_time TYPE t
      RETURNING
        VALUE(rv_stamp) TYPE timestampl.
    CLASS-METHODS open_status
      IMPORTING iv_status TYPE swwwihead-wi_stat
      RETURNING VALUE(rv_yes) TYPE abap_bool.
    CLASS-METHODS can_see
      IMPORTING iv_wiid TYPE sww_wiid
      RETURNING VALUE(rv_yes) TYPE abap_bool.
    CLASS-METHODS can_act
      IMPORTING iv_wiid TYPE sww_wiid
      RETURNING VALUE(rv_yes) TYPE abap_bool.
    CLASS-METHODS ensure_action
      IMPORTING iv_wiid TYPE sww_wiid
      RETURNING VALUE(rs_out) TYPE ty_outcome.
    CLASS-METHODS state_filter
      IMPORTING io_request TYPE REF TO if_rap_query_request
      RETURNING VALUE(rt_states) TYPE swfartwista
      RAISING zcx_zevo_wf.
    CLASS-METHODS dialog_user_ok
      IMPORTING iv_user TYPE syuname
      RETURNING VALUE(rv_yes) TYPE abap_bool.
    CLASS-METHODS element_allowed
      IMPORTING iv_name TYPE string
      RETURNING VALUE(rv_yes) TYPE abap_bool.
    CLASS-METHODS is_flexible
      IMPORTING iv_wf TYPE zevo_ce_wf_definition-workflowdefid
      RETURNING VALUE(rv_yes) TYPE abap_bool.
    CLASS-METHODS probe_flexible.
    CLASS-METHODS definitions
      RETURNING VALUE(rt_rows) TYPE tt_definition.
    CLASS-METHODS count_into
      CHANGING ct_rows TYPE tt_definition
      RAISING  zcx_zevo_wf.
    CLASS-METHODS workitems
      IMPORTING
        iv_power  TYPE abap_bool
        it_states TYPE swfartwista
      RETURNING VALUE(rt_rows) TYPE tt_workitem
      RAISING zcx_zevo_wf.
    CLASS-METHODS open_worklist
      IMPORTING
        iv_user   TYPE syuname
        it_types  TYPE swfartwitp
        it_states TYPE swfartwista
      RETURNING VALUE(rt_open) TYPE tt_open_wi
      RAISING zcx_zevo_wf.
    CLASS-METHODS fill_decisions
      CHANGING ct_rows TYPE tt_workitem.
    CLASS-METHODS objects_of
      IMPORTING iv_wiid TYPE sww_wiid
      EXPORTING ev_type TYPE zevo_ce_workitem-businessobjtype
                ev_key  TYPE zevo_ce_workitem-businessobjkey.
    CLASS-METHODS agent_of
      IMPORTING iv_wiid TYPE sww_wiid
      RETURNING VALUE(rv_user) TYPE syuname.
    CLASS-METHODS decision_json
      IMPORTING iv_wiid TYPE sww_wiid
      RETURNING VALUE(rv_json) TYPE string.
    CLASS-METHODS json_escape
      IMPORTING iv_text TYPE string
      RETURNING VALUE(rv_text) TYPE string.
    CLASS-METHODS wapi_failed
      IMPORTING
        it_msg        TYPE ANY TABLE
        iv_rc         TYPE i
      RETURNING
        VALUE(rs_out) TYPE ty_outcome.
    CLASS-METHODS read_substitutes
      RETURNING VALUE(rt_rows) TYPE tt_substitution
      RAISING   zcx_zevo_wf.
    CLASS-METHODS add_note
      IMPORTING
        iv_wiid TYPE sww_wiid
        iv_name TYPE string
        iv_note TYPE string
      RETURNING
        VALUE(rv_ok) TYPE abap_bool.
    CLASS-METHODS note_lines
      IMPORTING iv_note TYPE string
      RETURNING VALUE(rt_lines) TYPE soli_tab.
    CLASS-METHODS power_touch
      IMPORTING
        iv_code TYPE string
        iv_wiid TYPE sww_wiid.
ENDCLASS.
CLASS zevo_cl_wf_runtime IMPLEMENTATION.

  METHOD on_save.
    " Intentionally empty. SAP_WAPI_* is called with DO_COMMIT = space from the
    " action, because RAP returns the action result before the save phase.
    " If a target release only persists workflow updates from the save phase,
    " move those calls here and nowhere else.
  ENDMETHOD.

  METHOD reset.
    CLEAR: mt_personal, mv_personal, mt_header.
  ENDMETHOD.

  METHOD is_power.
    IF sy-uname IS INITIAL.
      RETURN.
    ENDIF.
    AUTHORITY-CHECK OBJECT 'ZEVO_WF' ID 'ZEVO_ACT' FIELD 'POWER'.
    rv_yes = xsdbool( sy-subrc = 0 ).
  ENDMETHOD.

  METHOD is_task.
    IF is_power( ) = abap_true.
      rv_yes = abap_true.
      RETURN.
    ENDIF.
    IF sy-uname IS INITIAL.
      RETURN.
    ENDIF.
    AUTHORITY-CHECK OBJECT 'ZEVO_WF' ID 'ZEVO_ACT' FIELD 'TASK'.
    rv_yes = xsdbool( sy-subrc = 0 ).
  ENDMETHOD.

  METHOD can_attempt_action.
    rv_yes = is_task( ).
  ENDMETHOD.

  METHOD can_attempt_start.
    rv_yes = is_power( ).
  ENDMETHOD.

  METHOD require.
    IF iv_power = abap_true.
      IF is_power( ) = abap_false.
        log_event( iv_code = 'AUTH_REJECT' iv_id = 'POWER' ).
        RAISE EXCEPTION TYPE zcx_zevo_wf EXPORTING textid = zcx_zevo_wf=>not_authorized.
      ENDIF.
    ELSEIF is_task( ) = abap_false.
      log_event( iv_code = 'AUTH_REJECT' iv_id = 'TASK' ).
      RAISE EXCEPTION TYPE zcx_zevo_wf EXPORTING textid = zcx_zevo_wf=>not_authorized.
    ENDIF.
  ENDMETHOD.

  METHOD log_event.
    DATA: ls_log TYPE bal_s_log,
          lv_handle TYPE balloghndl,
          ls_msg TYPE bal_s_msg.
    ls_log-object = 'ZEVO_WF'.
    ls_log-subobject = 'SECURITY'.
    ls_log-aluser = sy-uname.
    CALL FUNCTION 'BAL_LOG_CREATE'
      EXPORTING i_s_log = ls_log
      IMPORTING e_log_handle = lv_handle
      EXCEPTIONS OTHERS = 1.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    ls_msg-msgty = 'I'.
    ls_msg-msgid = 'ZEVO_WFM'.
    ls_msg-msgno = '020'.
    ls_msg-msgv1 = CONV symsgv( iv_code ).
    ls_msg-msgv2 = CONV symsgv( iv_id ).
    CALL FUNCTION 'BAL_LOG_MSG_ADD'
      EXPORTING i_log_handle = lv_handle i_s_msg = ls_msg
      EXCEPTIONS OTHERS = 1.
    CALL FUNCTION 'BAL_DB_SAVE'
      EXPORTING i_save_all = 'X'
      EXCEPTIONS OTHERS = 1.
  ENDMETHOD.

  METHOD fail.
    DATA(lv_v1) = CONV symsgv( iv_v1 ).
    DATA(lv_v2) = CONV symsgv( iv_v2 ).
    rs_out-ok = abap_false.
    rs_out-msgid = 'ZEVO_WFM'.
    rs_out-msgno = iv_msgno.
    rs_out-msgv1 = lv_v1.
    rs_out-msgv2 = lv_v2.
    MESSAGE ID 'ZEVO_WFM' TYPE 'E' NUMBER iv_msgno WITH lv_v1 lv_v2 INTO rs_out-message.
  ENDMETHOD.

  METHOD done.
    DATA(lv_v1) = CONV symsgv( iv_v1 ).
    rs_out-ok = abap_true.
    rs_out-msgid = 'ZEVO_WFM'.
    rs_out-msgno = iv_msgno.
    rs_out-msgv1 = lv_v1.
    rs_out-wiid = iv_wiid.
    MESSAGE ID 'ZEVO_WFM' TYPE 'S' NUMBER iv_msgno WITH lv_v1 INTO rs_out-message.
  ENDMETHOD.

  METHOD names.
    LOOP AT it_names INTO DATA(lv_name).
      APPEND to_upper( lv_name ) TO rt_out.
    ENDLOOP.
  ENDMETHOD.

  METHOD filters_of.
    TRY.
        DATA(lt_named) = io_request->get_filter( )->get_as_ranges( ).
      CATCH cx_sy_ref_is_initial.
        RETURN.
    ENDTRY.
    LOOP AT lt_named INTO DATA(ls_named).
      DATA(ls_out) = VALUE ty_named( name = to_upper( ls_named-name ) ).
      LOOP AT ls_named-range INTO DATA(ls_opt).
        APPEND VALUE ty_range(
          sign   = ls_opt-sign
          option = ls_opt-option
          low    = |{ ls_opt-low }|
          high   = |{ ls_opt-high }| ) TO ls_out-range.
      ENDLOOP.
      APPEND ls_out TO rt_out.
    ENDLOOP.
  ENDMETHOD.

  METHOD canon.
    rv_out = to_upper( condense( iv_value ) ).
    IF iv_kind = 'B'.
      IF rv_out = 'X' OR rv_out = 'TRUE' OR rv_out = '1'.
        rv_out = 'TRUE'.
      ELSE.
        rv_out = 'FALSE'.
      ENDIF.
      RETURN.
    ENDIF.
    IF iv_kind = 'D'.
      REPLACE ALL OCCURRENCES OF '-' IN rv_out WITH ''.
      REPLACE ALL OCCURRENCES OF '.' IN rv_out WITH ''.
      RETURN.
    ENDIF.
    IF rv_out CO '0123456789'.
      SHIFT rv_out LEFT DELETING LEADING '0'.
      IF rv_out IS INITIAL.
        rv_out = '0'.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD keep_row.
    rv_yes = abap_true.
    LOOP AT it_filters INTO DATA(ls_filter).
      ASSIGN COMPONENT ls_filter-name OF STRUCTURE is_row TO FIELD-SYMBOL(<val>).
      IF sy-subrc <> 0.
        RAISE EXCEPTION TYPE zcx_zevo_wf
          EXPORTING textid = zcx_zevo_wf=>filter_not_supported msgv1 = CONV symsgv( ls_filter-name ).
      ENDIF.
      DATA lv_kind TYPE c LENGTH 1.
      lv_kind = COND #( WHEN ls_filter-name CP 'IS*' THEN 'B'
                        WHEN ls_filter-name CP '*FROM' OR ls_filter-name CP '*TO' OR ls_filter-name = 'VALIDFROM' OR ls_filter-name = 'VALIDTO' THEN 'D'
                        ELSE 'C' ).
      DATA(lv_actual) = canon( iv_value = |{ <val> }| iv_kind = lv_kind ).
      DATA(lv_hit) = abap_false.
      DATA(lv_include) = abap_false.
      DATA(lv_has_include) = abap_false.
      DATA(lv_exclude) = abap_false.
      LOOP AT ls_filter-range INTO DATA(ls_range).
        DATA(lv_option) = to_upper( ls_range-option ).
        IF lv_option IS INITIAL.
          lv_option = 'EQ'.
        ENDIF.
        IF lv_option <> 'EQ' AND lv_option <> 'NE'
           AND NOT ( lv_kind = 'D' AND ( lv_option = 'GE' OR lv_option = 'GT'
                                      OR lv_option = 'LE' OR lv_option = 'LT'
                                      OR lv_option = 'BT' ) ).
          RAISE EXCEPTION TYPE zcx_zevo_wf
            EXPORTING textid = zcx_zevo_wf=>filter_not_supported msgv1 = CONV symsgv( ls_filter-name ).
        ENDIF.
        DATA(lv_low) = canon( iv_value = ls_range-low iv_kind = lv_kind ).
        DATA(lv_high) = canon( iv_value = ls_range-high iv_kind = lv_kind ).
        DATA(lv_match) = abap_false.
        CASE lv_option.
          WHEN 'EQ'.
            lv_match = xsdbool( lv_actual = lv_low ).
          WHEN 'NE'.
            lv_match = xsdbool( lv_actual <> lv_low ).
          WHEN 'GE'.
            lv_match = xsdbool( lv_actual >= lv_low ).
          WHEN 'GT'.
            lv_match = xsdbool( lv_actual > lv_low ).
          WHEN 'LE'.
            lv_match = xsdbool( lv_actual <= lv_low ).
          WHEN 'LT'.
            lv_match = xsdbool( lv_actual < lv_low ).
          WHEN 'BT'.
            IF lv_high IS INITIAL.
              RAISE EXCEPTION TYPE zcx_zevo_wf
                EXPORTING textid = zcx_zevo_wf=>filter_not_supported msgv1 = CONV symsgv( ls_filter-name ).
            ENDIF.
            lv_match = xsdbool( lv_actual >= lv_low AND lv_actual <= lv_high ).
        ENDCASE.
        IF to_upper( ls_range-sign ) = 'E'.
          IF lv_match = abap_true.
            lv_exclude = abap_true.
          ENDIF.
        ELSE.
          lv_has_include = abap_true.
          IF lv_match = abap_true.
            lv_include = abap_true.
          ENDIF.
        ENDIF.
      ENDLOOP.
      IF ls_filter-range IS INITIAL.
        CONTINUE.
      ENDIF.
      IF lv_exclude = abap_true OR ( lv_has_include = abap_true AND lv_include = abap_false ).
        rv_yes = abap_false.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD apply_query.
    DATA(lt_filters) = filters_of( io_request ).
    DATA(lt_allowed) = names( it_allowed ).
    LOOP AT lt_filters INTO DATA(ls_filter).
      IF NOT line_exists( lt_allowed[ table_line = ls_filter-name ] ).
        RAISE EXCEPTION TYPE zcx_zevo_wf
          EXPORTING textid = zcx_zevo_wf=>filter_not_supported msgv1 = CONV symsgv( ls_filter-name ).
      ENDIF.
    ENDLOOP.
    DATA lr_keep TYPE REF TO data.
    CREATE DATA lr_keep LIKE ct_rows.
    FIELD-SYMBOLS <keep> TYPE STANDARD TABLE.
    ASSIGN lr_keep->* TO <keep>.
    LOOP AT ct_rows ASSIGNING FIELD-SYMBOL(<row>).
      IF keep_row( is_row = <row> it_filters = lt_filters ) = abap_true.
        APPEND <row> TO <keep>.
      ENDIF.
    ENDLOOP.
    CLEAR ct_rows.
    LOOP AT <keep> ASSIGNING <row>.
      APPEND <row> TO ct_rows.
    ENDLOOP.

    DATA(lt_sort) = io_request->get_sort_elements( ).
    DATA lt_rev TYPE SORTED TABLE OF string WITH UNIQUE KEY table_line.
    LOOP AT lt_sort INTO DATA(ls_sort).
      DATA(lv_sort) = to_upper( ls_sort-element_name ).
      IF NOT line_exists( lt_allowed[ table_line = lv_sort ] ).
        RAISE EXCEPTION TYPE zcx_zevo_wf
          EXPORTING textid = zcx_zevo_wf=>filter_not_supported msgv1 = CONV symsgv( lv_sort ).
      ENDIF.
      INSERT lv_sort INTO TABLE lt_rev.
      TRY.
          IF ls_sort-descending = abap_true.
            SORT ct_rows STABLE BY (lv_sort) DESCENDING.
          ELSE.
            SORT ct_rows STABLE BY (lv_sort) ASCENDING.
          ENDIF.
        CATCH cx_sy_itab_dyn_loop.
          RAISE EXCEPTION TYPE zcx_zevo_wf
            EXPORTING textid = zcx_zevo_wf=>filter_not_supported msgv1 = CONV symsgv( lv_sort ).
      ENDTRY.
    ENDLOOP.

    ev_skip = 0.
    ev_top = -1.
    DATA(lo_page) = io_request->get_paging( ).
    IF lo_page IS BOUND.
      ev_skip = lo_page->get_offset( ).
      ev_top = lo_page->get_page_size( ).
    ENDIF.
  ENDMETHOD.

  METHOD slice.
    DATA(lv_top) = iv_top.
    IF lv_top < 0 OR lv_top > c_max_top.
      lv_top = c_max_top.
    ENDIF.
    DATA(lv_from) = COND i( WHEN iv_skip < 0 THEN 1 ELSE iv_skip + 1 ).
    DATA(lv_to) = lv_from + lv_top - 1.
    DATA lr TYPE REF TO data.
    CREATE DATA lr LIKE ct_rows.
    FIELD-SYMBOLS <page> TYPE STANDARD TABLE.
    ASSIGN lr->* TO <page>.
    LOOP AT ct_rows ASSIGNING FIELD-SYMBOL(<row>) FROM lv_from TO lv_to.
      APPEND <row> TO <page>.
    ENDLOOP.
    CLEAR ct_rows.
    LOOP AT <page> ASSIGNING <row>.
      APPEND <row> TO ct_rows.
    ENDLOOP.
  ENDMETHOD.

  METHOD requested.
    DATA(lt_req) = io_request->get_requested_elements( ).
    IF lt_req IS INITIAL.
      rv_yes = abap_true.
      RETURN.
    ENDIF.
    LOOP AT lt_req ASSIGNING FIELD-SYMBOL(<el>).
      ASSIGN COMPONENT 'NAME' OF STRUCTURE <el> TO FIELD-SYMBOL(<name>).
      IF sy-subrc <> 0.
        ASSIGN COMPONENT 'ELEMENT_NAME' OF STRUCTURE <el> TO <name>.
      ENDIF.
      DATA(lv_name) = COND string( WHEN <name> IS ASSIGNED THEN to_upper( |{ <name> }| ) ELSE to_upper( |{ <el> }| ) ).
      UNASSIGN <name>.
      IF lv_name = to_upper( iv_name ).
        rv_yes = abap_true.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD field_used.
    IF requested( iv_name = iv_name io_request = io_request ) = abap_true.
      rv_yes = abap_true.
      RETURN.
    ENDIF.
    DATA(lt_filters) = filters_of( io_request ).
    rv_yes = xsdbool( line_exists( lt_filters[ name = to_upper( iv_name ) ] ) ).
  ENDMETHOD.

  METHOD load_personal.
    IF mv_personal = abap_true.
      RETURN.
    ENDIF.
    DATA lt_wl TYPE STANDARD TABLE OF swr_wihdr.
    CALL FUNCTION 'SAP_WAPI_CREATE_WORKLIST'
      EXPORTING user = sy-uname
      TABLES worklist = lt_wl
      EXCEPTIONS OTHERS = 1.
    LOOP AT lt_wl INTO DATA(ls_wl).
      INSERT ls_wl-wi_id INTO TABLE mt_personal.
    ENDLOOP.
    mv_personal = abap_true.
  ENDMETHOD.

  METHOD in_personal.
    load_personal( ).
    rv_yes = xsdbool( line_exists( mt_personal[ table_line = iv_wiid ] ) ).
  ENDMETHOD.

  METHOD header_of.
    READ TABLE mt_header INTO rs_head WITH KEY wi_id = iv_wiid.
    IF sy-subrc = 0.
      RETURN.
    ENDIF.
    CALL FUNCTION 'SWW_WI_HEADER_READ'
      EXPORTING wi_id = iv_wiid
      IMPORTING wi_header = rs_head
      EXCEPTIONS read_failed = 1 OTHERS = 2.
    IF sy-subrc = 0 AND rs_head-wi_id IS NOT INITIAL.
      INSERT rs_head INTO TABLE mt_header.
    ELSE.
      CLEAR rs_head.
    ENDIF.
  ENDMETHOD.

  METHOD workflow_of.
    DATA lv_id TYPE sww_wiid.
    lv_id = iv_wiid.
    DO 16 TIMES.
      DATA(ls_head) = header_of( lv_id ).
      IF ls_head-wi_id IS INITIAL.
        RETURN.
      ENDIF.
      DATA(lv_task) = condense( |{ ls_head-wi_rh_task }| ).
      IF ls_head-wi_type = 'F' OR ( strlen( lv_task ) >= 2 AND lv_task(2) = 'WS' ).
      rv_wf = lv_task.
      IF strlen( rv_wf ) >= 2 AND rv_wf(2) <> 'WS' AND strlen( rv_wf ) <= 8.
        rv_wf = |WS{ condense( rv_wf ) }|.
      ENDIF.
        RETURN.
      ENDIF.
      IF ls_head-wi_chckwi IS INITIAL OR ls_head-wi_chckwi = lv_id.
        RETURN.
      ENDIF.
      lv_id = ls_head-wi_chckwi.
    ENDDO.
  ENDMETHOD.

  METHOD as_wiid.
    TRY.
        rv_id = CONV sww_wiid( |{ condense( iv_raw ) ALPHA = IN }| ).
      CATCH cx_sy_conversion_error.
        CLEAR rv_id.
    ENDTRY.
  ENDMETHOD.

  METHOD as_stamp.
    IF iv_date IS INITIAL.
      RETURN.
    ENDIF.
    CONVERT DATE iv_date TIME iv_time INTO TIME STAMP rv_stamp TIME ZONE sy-zonlo.
    IF sy-subrc <> 0.
      CLEAR rv_stamp.
    ENDIF.
  ENDMETHOD.

  METHOD open_status.
    rv_yes = xsdbool( iv_status = 'READY' OR iv_status = 'SELECTED' OR iv_status = 'STARTED' OR iv_status = 'ERROR' ).
  ENDMETHOD.

  METHOD can_see.
    DATA(ls_head) = header_of( iv_wiid ).
    IF ls_head-wi_id IS INITIAL OR ls_head-wi_type <> 'W'.
      RETURN.
    ENDIF.
    IF is_power( ) = abap_true.
      rv_yes = abap_true.
      RETURN.
    ENDIF.
    IF is_task( ) = abap_false.
      RETURN.
    ENDIF.
    IF in_personal( iv_wiid ) = abap_true
       OR to_upper( condense( |{ ls_head-wi_aagent }| ) ) = sy-uname.
      rv_yes = abap_true.
      RETURN.
    ENDIF.
    rv_yes = xsdbool( agent_of( iv_wiid ) = sy-uname ).
  ENDMETHOD.

  METHOD can_act.
    IF is_power( ) = abap_true.
      DATA(ls_head) = header_of( iv_wiid ).
      rv_yes = xsdbool( ls_head-wi_id IS NOT INITIAL AND open_status( ls_head-wi_stat ) = abap_true ).
      RETURN.
    ENDIF.
    IF is_task( ) = abap_false.
      RETURN.
    ENDIF.
    rv_yes = in_personal( iv_wiid ).
  ENDMETHOD.

  METHOD ensure_action.
    rs_out-ok = abap_true.
    IF can_see( iv_wiid ) = abap_false.
      rs_out = fail( iv_msgno = '002' iv_v1 = |{ iv_wiid }| ).
      RETURN.
    ENDIF.
    IF can_act( iv_wiid ) = abap_false.
      rs_out = fail( iv_msgno = '008' iv_v1 = |{ iv_wiid }| ).
    ENDIF.
  ENDMETHOD.

  METHOD state_filter.
    DATA(lt_named) = filters_of( io_request ).
    READ TABLE lt_named INTO DATA(ls_status) WITH KEY name = 'STATUS'.
    DATA(lv_specific) = abap_false.
    IF sy-subrc = 0.
      lv_specific = abap_true.
      LOOP AT ls_status-range INTO DATA(ls_range).
        DATA(lv_option) = to_upper( ls_range-option ).
        IF lv_option IS INITIAL.
          lv_option = 'EQ'.
        ENDIF.
        IF to_upper( ls_range-sign ) = 'E' OR lv_option <> 'EQ'.
          lv_specific = abap_false.
          EXIT.
        ENDIF.
        APPEND VALUE #( sign = 'I' option = 'EQ' low = CONV swwwihead-wi_stat( to_upper( condense( ls_range-low ) ) ) ) TO rt_states.
      ENDLOOP.
    ENDIF.
    IF lv_specific = abap_false OR rt_states IS INITIAL.
      CLEAR rt_states.
      APPEND VALUE #( sign = 'I' option = 'EQ' low = 'WAITING' ) TO rt_states.
      APPEND VALUE #( sign = 'I' option = 'EQ' low = 'READY' ) TO rt_states.
      APPEND VALUE #( sign = 'I' option = 'EQ' low = 'SELECTED' ) TO rt_states.
      APPEND VALUE #( sign = 'I' option = 'EQ' low = 'STARTED' ) TO rt_states.
      APPEND VALUE #( sign = 'I' option = 'EQ' low = 'COMMITTED' ) TO rt_states.
      APPEND VALUE #( sign = 'I' option = 'EQ' low = 'COMPLETED' ) TO rt_states.
      APPEND VALUE #( sign = 'I' option = 'EQ' low = 'ERROR' ) TO rt_states.
      APPEND VALUE #( sign = 'I' option = 'EQ' low = 'CANCELLED' ) TO rt_states.
    ENDIF.
  ENDMETHOD.

  METHOD dialog_user_ok.
    DATA(lv_user) = CONV syuname( to_upper( condense( iv_user ) ) ).
    IF lv_user IS INITIAL OR lv_user = sy-uname.
      RETURN.
    ENDIF.
    SELECT SINGLE ustyp, uflag, gltgv, gltgb
      FROM usr02
      WHERE bname = @lv_user
      INTO @DATA(ls_user).
    IF sy-subrc <> 0 OR ls_user-ustyp <> 'A' OR ls_user-uflag <> 0.
      RETURN.
    ENDIF.
    IF ls_user-gltgv IS NOT INITIAL AND ls_user-gltgv > sy-datum.
      RETURN.
    ENDIF.
    IF ls_user-gltgb IS NOT INITIAL AND ls_user-gltgb < sy-datum.
      RETURN.
    ENDIF.
    rv_yes = abap_true.
  ENDMETHOD.

  METHOD element_allowed.
    DATA(lv_name) = to_upper( condense( iv_name ) ).
    IF lv_name IS INITIAL OR strlen( lv_name ) > 32 OR lv_name(1) = '_'.
      RETURN.
    ENDIF.
    IF NOT lv_name CO 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_'.
      RETURN.
    ENDIF.
    IF lv_name = 'WF_INITIATOR' OR lv_name = 'WI_OBJECT_ID' OR lv_name = 'WI_LEADING_OBJECT'.
      RETURN.
    ENDIF.
    rv_yes = abap_true.
  ENDMETHOD.

  METHOD probe_flexible.
    IF mv_flex_ready = abap_true.
      RETURN.
    ENDIF.
    mv_flex_ready = abap_true.
    DATA lt_tabs TYPE string_table.
    DATA lt_cols TYPE string_table.
    lt_tabs = VALUE #( ( `SWF_FLEX_SCENARIO` ) ( `SWF_FLEX_SCACT` ) ( `SWF_FLEX_DEF` ) ).
    lt_cols = VALUE #( ( `SCENARIO` ) ( `SCENARIO_ID` ) ).
    LOOP AT lt_tabs INTO DATA(lv_tab).
      LOOP AT lt_cols INTO DATA(lv_col).
        TRY.
            DATA lt_probe TYPE STANDARD TABLE OF string.
            SELECT (lv_col) FROM (lv_tab) INTO TABLE @lt_probe UP TO 1 ROWS.
            mv_flex_tab = lv_tab.
            mv_flex_col = lv_col.
            RETURN.
          CATCH cx_sy_dynamic_osql_error cx_sy_open_sql_error.
            CONTINUE.
        ENDTRY.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD is_flexible.
    " Fixed-length ids keep trailing blanks. The checks and the SQL literal use the trimmed id.
    DATA(lv_wf) = CONV string( iv_wf ).
    IF lv_wf IS INITIAL OR NOT lv_wf CO 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'.
      RETURN.
    ENDIF.
    probe_flexible( ).
    IF mv_flex_tab IS INITIAL OR mv_flex_col IS INITIAL.
      RETURN.
    ENDIF.
    DATA(lv_where) = |{ mv_flex_col } = '{ lv_wf }'|.
    TRY.
        SELECT SINGLE @abap_true FROM (mv_flex_tab) INTO @rv_yes WHERE (lv_where).
      CATCH cx_sy_dynamic_osql_error cx_sy_open_sql_error.
        CLEAR rv_yes.
    ENDTRY.
    IF rv_yes = abap_true OR strlen( lv_wf ) <= 2.
      RETURN.
    ENDIF.
    DATA(lv_num) = lv_wf+2.
    IF NOT lv_num CO '0123456789'.
      RETURN.
    ENDIF.
    lv_where = |{ mv_flex_col } = '{ lv_num }'|.
    TRY.
        SELECT SINGLE @abap_true FROM (mv_flex_tab) INTO @rv_yes WHERE (lv_where).
      CATCH cx_sy_dynamic_osql_error cx_sy_open_sql_error.
        CLEAR rv_yes.
    ENDTRY.
  ENDMETHOD.

  METHOD definitions.
    " HRP1000 has no SUBTY column. Infotype 1000 is keyed by language, so the definition subtype stays initial.
    SELECT otype, objid, stext, langu, istat, begda, endda, seqnr
      FROM hrp1000
      WHERE plvar = '01'
        AND otype = 'WS'
        AND infty = '1000'
        AND langu IN ( @sy-langu, 'E' )
      INTO TABLE @DATA(lt_hrp).

    TYPES:
      BEGIN OF ty_text,
        objid TYPE hrp1000-objid,
        istat TYPE hrp1000-istat,
        begda TYPE hrp1000-begda,
        endda TYPE hrp1000-endda,
        seqnr TYPE hrp1000-seqnr,
        subty TYPE zevo_ce_wf_definition-subtype,
        langu TYPE sy-langu,
        stext TYPE hrp1000-stext,
      END OF ty_text.
    DATA lt_text TYPE HASHED TABLE OF ty_text WITH UNIQUE KEY objid istat begda endda seqnr subty.
    LOOP AT lt_hrp INTO DATA(ls_hrp).
      READ TABLE lt_text ASSIGNING FIELD-SYMBOL(<text>)
        WITH TABLE KEY objid = ls_hrp-objid
                       istat = ls_hrp-istat
                       begda = ls_hrp-begda
                       endda = ls_hrp-endda
                       seqnr = ls_hrp-seqnr
                       subty = space.
      IF sy-subrc <> 0.
        INSERT VALUE ty_text(
          objid = ls_hrp-objid
          istat = ls_hrp-istat
          begda = ls_hrp-begda
          endda = ls_hrp-endda
          seqnr = ls_hrp-seqnr
          langu = ls_hrp-langu
          stext = ls_hrp-stext ) INTO TABLE lt_text.
      ELSEIF ls_hrp-langu = sy-langu OR ( <text>-langu <> sy-langu AND ls_hrp-langu = 'E' ).
        <text>-langu = ls_hrp-langu.
        <text>-stext = ls_hrp-stext.
      ENDIF.
    ENDLOOP.

    " SWETYPV reads SWFDEVENA and SWFDEVTYP. The workflow id is RECTYPEID, linked by RECTYPE.
    TYPES:
      BEGIN OF ty_swe,
        objtype TYPE string,
        event   TYPE string,
        rectype TYPE string,
      END OF ty_swe.
    DATA lt_swe2 TYPE STANDARD TABLE OF ty_swe.
    SELECT ena~objtype, ena~event, typ~rectypeid AS rectype
      FROM swfdevena AS ena
      INNER JOIN swfdevtyp AS typ ON typ~rectype = ena~rectype
      INTO CORRESPONDING FIELDS OF TABLE @lt_swe2.
    DATA lt_link TYPE HASHED TABLE OF ty_link WITH UNIQUE KEY wf.
    LOOP AT lt_swe2 INTO DATA(ls_swe).
      DATA(lv_rec) = CONV zevo_ce_wf_definition-workflowdefid( to_upper( condense( |{ ls_swe-rectype }| ) ) ).
      IF strlen( lv_rec ) < 2 OR lv_rec(2) <> 'WS'.
        CONTINUE.
      ENDIF.
      IF NOT line_exists( lt_link[ wf = lv_rec ] ).
        INSERT VALUE ty_link(
          wf = lv_rec
          obj = CONV zevo_ce_wf_definition-businessobjtype( condense( |{ ls_swe-objtype }| ) )
          event = CONV zevo_ce_wf_definition-eventname( condense( |{ ls_swe-event }| ) ) ) INTO TABLE lt_link.
      ENDIF.
    ENDLOOP.

    LOOP AT lt_text INTO DATA(ls_text).
      DATA(lv_wf) = CONV zevo_ce_wf_definition-workflowdefid( condense( |WS{ ls_text-objid }| ) ).
      DATA(ls_row) = VALUE zevo_ce_wf_definition(
        workflowdefid = lv_wf
        objectstatus = ls_text-istat
        validfrom = ls_text-begda
        validto = ls_text-endda
        sequencenumber = ls_text-seqnr
        subtype = ls_text-subty
        workflowname = ls_text-stext ).
      READ TABLE lt_link INTO DATA(ls_link) WITH TABLE KEY wf = lv_wf.
      IF sy-subrc = 0.
        ls_row-businessobjtype = ls_link-obj.
        ls_row-eventname = ls_link-event.
      ENDIF.
      ls_row-isflexibleworkflow = is_flexible( lv_wf ).
      IF ls_row-isflexibleworkflow = abap_true.
        ls_row-scenarioid = lv_wf.
      ENDIF.
      IF ls_row-objectstatus = '1'
         AND ls_row-validfrom <= sy-datum
         AND ls_row-validto >= sy-datum
         AND NOT line_exists( lt_link[ wf = lv_wf ] )
         AND ls_row-isflexibleworkflow = abap_false.
        ls_row-istechnicallystartable = abap_true.
      ELSE.
        ls_row-istechnicallystartable = abap_false.
      ENDIF.
      APPEND ls_row TO rt_rows.
    ENDLOOP.
  ENDMETHOD.

  METHOD count_into.
    DATA lt_count TYPE HASHED TABLE OF ty_count WITH UNIQUE KEY wf.
    load_personal( ).
    LOOP AT mt_personal INTO DATA(lv_mine).
      DATA(ls_head) = header_of( lv_mine ).
      IF ls_head-wi_stat <> 'READY' AND ls_head-wi_stat <> 'SELECTED'.
        CONTINUE.
      ENDIF.
      DATA(lv_wf) = workflow_of( lv_mine ).
      IF lv_wf IS INITIAL.
        CONTINUE.
      ENDIF.
      READ TABLE lt_count ASSIGNING FIELD-SYMBOL(<count>) WITH TABLE KEY wf = lv_wf.
      IF sy-subrc <> 0.
        INSERT VALUE ty_count( wf = lv_wf ) INTO TABLE lt_count ASSIGNING <count>.
      ENDIF.
      <count>-mine = <count>-mine + 1.
    ENDLOOP.

    DATA lt_type TYPE swfartwitp.
    DATA lt_state TYPE swfartwista.
    APPEND VALUE #( sign = 'I' option = 'EQ' low = 'W' ) TO lt_type.
    APPEND VALUE #( sign = 'I' option = 'EQ' low = 'READY' ) TO lt_state.
    APPEND VALUE #( sign = 'I' option = 'EQ' low = 'SELECTED' ) TO lt_state.
    APPEND VALUE #( sign = 'I' option = 'EQ' low = 'STARTED' ) TO lt_state.
    APPEND VALUE #( sign = 'I' option = 'EQ' low = 'ERROR' ) TO lt_state.
    DATA(lt_open) = open_worklist( iv_user = VALUE syuname( ) it_types = lt_type it_states = lt_state ).
    LOOP AT lt_open INTO DATA(ls_open).
      lv_wf = workflow_of( ls_open-wi_id ).
      IF lv_wf IS INITIAL.
        CONTINUE.
      ENDIF.
      READ TABLE lt_count ASSIGNING <count> WITH TABLE KEY wf = lv_wf.
      IF sy-subrc <> 0.
        INSERT VALUE ty_count( wf = lv_wf ) INTO TABLE lt_count ASSIGNING <count>.
      ENDIF.
      CASE ls_open-wi_stat.
        WHEN 'READY'.
          <count>-ready = <count>-ready + 1.
        WHEN 'SELECTED'.
          <count>-selected = <count>-selected + 1.
        WHEN 'STARTED'.
          <count>-started = <count>-started + 1.
        WHEN 'ERROR'.
          <count>-error = <count>-error + 1.
      ENDCASE.
    ENDLOOP.

    LOOP AT ct_rows ASSIGNING FIELD-SYMBOL(<row>).
      READ TABLE lt_count INTO DATA(ls_count) WITH TABLE KEY wf = <row>-workflowdefid.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      <row>-activeinboxcount = ls_count-mine.
      <row>-readycount = ls_count-ready.
      <row>-selectedcount = ls_count-selected.
      <row>-startedcount = ls_count-started.
      <row>-errorcount = ls_count-error.
    ENDLOOP.
  ENDMETHOD.

  METHOD objects_of.
    " Read the stored object link. SAP_WAPI_GET_OBJECTS instantiates it and asserts in CL_POBJ_LEVEL.
    CLEAR: ev_type, ev_key.
    SELECT typeid, instid, wi_reltype
      FROM sww_wi2obj
      WHERE wi_id = @iv_wiid
        AND removed = @abap_false
      INTO TABLE @DATA(lt_obj).
    LOOP AT lt_obj INTO DATA(ls_obj) WHERE wi_reltype = '01' AND typeid IS NOT INITIAL.
      ev_type = condense( |{ ls_obj-typeid }| ).
      ev_key = condense( |{ ls_obj-instid }| ).
      RETURN.
    ENDLOOP.
    LOOP AT lt_obj INTO ls_obj WHERE typeid IS NOT INITIAL AND wi_reltype <> '03'.
      ev_type = condense( |{ ls_obj-typeid }| ).
      ev_key = condense( |{ ls_obj-instid }| ).
      RETURN.
    ENDLOOP.
  ENDMETHOD.

  METHOD agent_of.
    " SAP_WAPI_GET_WI_AGENTS loads personnel process objects and asserts in CL_POBJ_LEVEL on this system.
    DATA(ls_head) = header_of( iv_wiid ).
    rv_user = ls_head-wi_aagent.
  ENDMETHOD.

  METHOD json_escape.
    rv_text = iv_text.
    REPLACE ALL OCCURRENCES OF '\' IN rv_text WITH '\\'.
    REPLACE ALL OCCURRENCES OF '"' IN rv_text WITH '\"'.
    DATA lv_clean TYPE string.
    DATA lv_off TYPE i.
    WHILE lv_off < strlen( rv_text ).
      DATA(lv_char) = rv_text+lv_off(1).
      IF lv_char >= ` `.
        lv_clean = |{ lv_clean }{ lv_char }|.
      ENDIF.
      lv_off = lv_off + 1.
    ENDWHILE.
    rv_text = lv_clean.
  ENDMETHOD.

  METHOD decision_json.
    DATA lt_alt TYPE STANDARD TABLE OF swr_decialts.
    DATA lt_msg TYPE STANDARD TABLE OF swr_messag.
    CALL FUNCTION 'SAP_WAPI_DECISION_READ'
      EXPORTING workitem_id = iv_wiid language = sy-langu
      TABLES alternatives = lt_alt message_lines = lt_msg
      EXCEPTIONS OTHERS = 1.
    IF sy-subrc <> 0 OR lt_alt IS INITIAL.
      RETURN.
    ENDIF.
    DATA lv_body TYPE string.
    LOOP AT lt_alt ASSIGNING FIELD-SYMBOL(<alt>).
      ASSIGN COMPONENT 'ALTKEY' OF STRUCTURE <alt> TO FIELD-SYMBOL(<key>).
      IF sy-subrc <> 0.
        ASSIGN COMPONENT 'DECISION_KEY' OF STRUCTURE <alt> TO <key>.
      ENDIF.
      ASSIGN COMPONENT 'ALTTEXT' OF STRUCTURE <alt> TO FIELD-SYMBOL(<text>).
      IF sy-subrc <> 0.
        ASSIGN COMPONENT 'DECISION_TEXT' OF STRUCTURE <alt> TO <text>.
      ENDIF.
      IF <key> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.
      DATA(lv_text) = `` .
      IF <text> IS ASSIGNED.
        lv_text = json_escape( |{ <text> }| ).
      ENDIF.
      IF lv_body IS NOT INITIAL.
        lv_body = |{ lv_body },|.
      ENDIF.
      lv_body = |{ lv_body }\{"key":"{ json_escape( |{ <key> }| ) }","text":"{ lv_text }"\}|.
      UNASSIGN: <key>, <text>.
    ENDLOOP.
    IF lv_body IS NOT INITIAL.
      rv_json = |[{ lv_body }]|.
    ENDIF.
  ENDMETHOD.

  METHOD fill_decisions.
    LOOP AT ct_rows ASSIGNING FIELD-SYMBOL(<row>).
      <row>-decisionoptionsjson = decision_json( as_wiid( <row>-workitemid ) ).
    ENDLOOP.
  ENDMETHOD.

  METHOD open_worklist.
    " This release does not have a parameter named WORKLIST. Pass every
    " non-optional parameter from the active interface, then read the result
    " table whose line contains WI_ID. A bad call returns selection_unavailable.
    SELECT *
      FROM fupararef
      WHERE funcname = 'SWI_QUERY_WORKITEMS'
        AND r3state = 'A'
      INTO TABLE @DATA(lt_iface).
    IF lt_iface IS INITIAL.
      RAISE EXCEPTION TYPE zcx_zevo_wf
        EXPORTING textid = zcx_zevo_wf=>selection_unavailable
                  msgv1  = 'SWI_QUERY_WORKITEMS'.
    ENDIF.

    TYPES:
      BEGIN OF ty_slot,
        name      TYPE fupararef-parameter,
        paramtype TYPE fupararef-paramtype,
        score     TYPE i,
        value     TYPE REF TO data,
      END OF ty_slot.
    DATA lt_slot TYPE STANDARD TABLE OF ty_slot.
    DATA lt_parm TYPE abap_func_parmbind_tab.
    DATA lv_langu TYPE sylangu.
    DATA lv_user TYPE syuname.
    DATA lv_name TYPE fupararef-parameter.
    DATA lv_parm TYPE abap_parmname.
    DATA lv_kind LIKE abap_func_exporting.
    DATA lv_score TYPE i.
    DATA lv_detail TYPE symsgv.
    DATA lr_val TYPE REF TO data.
    FIELD-SYMBOLS <list> TYPE ANY TABLE.
    FIELD-SYMBOLS <line> TYPE any.
    FIELD-SYMBOLS <id> TYPE any.
    FIELD-SYMBOLS <stat> TYPE any.
    lv_langu = sy-langu.
    lv_user = iv_user.

    LOOP AT lt_iface INTO DATA(ls_par) WHERE paramtype <> 'X'.
      lv_name = ls_par-parameter.
      CLEAR: lr_val, lv_kind, lv_score.
      IF ls_par-paramtype = 'I' AND lv_name = 'LANGUAGE'.
        GET REFERENCE OF lv_langu INTO lr_val.
        lv_kind = abap_func_exporting.
      ELSEIF ls_par-paramtype = 'I' AND lv_name = 'USER'.
        GET REFERENCE OF lv_user INTO lr_val.
        lv_kind = abap_func_exporting.
      ELSEIF ls_par-paramtype = 'I' AND lv_name = 'WI_TYPE_FILTER'.
        GET REFERENCE OF it_types INTO lr_val.
        lv_kind = abap_func_exporting.
      ELSEIF ls_par-paramtype = 'I' AND lv_name = 'WI_STATE_FILTER'.
        GET REFERENCE OF it_states INTO lr_val.
        lv_kind = abap_func_exporting.
      ELSEIF ls_par-structure IS INITIAL.
        IF ls_par-optional = 'X'.
          CONTINUE.
        ENDIF.
        lv_detail = CONV symsgv( lv_name ).
        RAISE EXCEPTION TYPE zcx_zevo_wf
          EXPORTING textid = zcx_zevo_wf=>selection_unavailable
                    msgv1  = lv_detail.
      ELSEIF ls_par-paramtype = 'I' AND ls_par-optional = 'X'.
        CONTINUE.
      ELSE.
        TRY.
            IF ls_par-paramtype = 'T'.
              CREATE DATA lr_val TYPE STANDARD TABLE OF (ls_par-structure).
            ELSE.
              CREATE DATA lr_val TYPE (ls_par-structure).
            ENDIF.
          CATCH cx_sy_create_data_error.
            TRY.
                CREATE DATA lr_val TYPE (ls_par-structure).
              CATCH cx_sy_create_data_error.
                lv_detail = CONV symsgv( lv_name ).
                RAISE EXCEPTION TYPE zcx_zevo_wf
                  EXPORTING textid = zcx_zevo_wf=>selection_unavailable
                            msgv1  = lv_detail.
            ENDTRY.
        ENDTRY.
        IF ls_par-paramtype = 'T'.
          lv_kind = abap_func_tables.
        ELSEIF ls_par-paramtype = 'C'.
          lv_kind = abap_func_changing.
        ELSEIF ls_par-paramtype = 'E'.
          lv_kind = abap_func_importing.
        ELSE.
          lv_kind = abap_func_exporting.
        ENDIF.
        IF lv_name CS 'WORK' OR ls_par-structure CS 'WIHDR' OR ls_par-structure = 'SWRTWIHDR'.
          lv_score = 2.
        ENDIF.
      ENDIF.
      IF lr_val IS NOT BOUND.
        lv_detail = CONV symsgv( lv_name ).
        RAISE EXCEPTION TYPE zcx_zevo_wf
          EXPORTING textid = zcx_zevo_wf=>selection_unavailable
                    msgv1  = lv_detail.
      ENDIF.
      lv_parm = lv_name.
      INSERT VALUE #( name = lv_parm kind = lv_kind value = lr_val ) INTO TABLE lt_parm.
      IF ls_par-paramtype = 'E' OR ls_par-paramtype = 'T' OR ls_par-paramtype = 'C'.
        APPEND VALUE #( name = lv_name paramtype = ls_par-paramtype score = lv_score value = lr_val ) TO lt_slot.
      ENDIF.
    ENDLOOP.

    TRY.
        CALL FUNCTION 'SWI_QUERY_WORKITEMS' PARAMETER-TABLE lt_parm.
      CATCH cx_root INTO DATA(lx_call).
        IF lx_call IS INSTANCE OF cx_sy_dyn_call_parameter_error.
          lv_detail = CONV symsgv( CAST cx_sy_dyn_call_parameter_error( lx_call )->parameter ).
        ENDIF.
        IF lv_detail IS INITIAL.
          lv_detail = CONV symsgv( lx_call->get_text( ) ).
        ENDIF.
        RAISE EXCEPTION TYPE zcx_zevo_wf
          EXPORTING textid   = zcx_zevo_wf=>selection_unavailable
                    previous = lx_call
                    msgv1    = lv_detail.
    ENDTRY.

    DATA lr_best TYPE REF TO data.
    DATA lv_best TYPE i VALUE -1.
    DATA lv_rows TYPE i.
    DATA lv_id TYPE sww_wiid.
    DATA lv_stat TYPE swwwihead-wi_stat.
    LOOP AT lt_slot INTO DATA(ls_slot).
      ASSIGN ls_slot-value->* TO <list>.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      CREATE DATA lr_val LIKE LINE OF <list>.
      ASSIGN lr_val->* TO <line>.
      ASSIGN COMPONENT 'WI_ID' OF STRUCTURE <line> TO <id>.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      lv_rows = lines( <list> ).
      lv_score = ls_slot-score.
      IF lv_rows > 0.
        lv_score = lv_score + 10.
      ENDIF.
      IF lv_score > lv_best.
        lv_best = lv_score.
        lr_best = ls_slot-value.
      ENDIF.
    ENDLOOP.
    IF lr_best IS NOT BOUND.
      RAISE EXCEPTION TYPE zcx_zevo_wf
        EXPORTING textid = zcx_zevo_wf=>selection_unavailable
                  msgv1  = 'WI_ID'.
    ENDIF.
    ASSIGN lr_best->* TO <list>.

    LOOP AT <list> ASSIGNING <line>.
      UNASSIGN <stat>.
      CLEAR: lv_id, lv_stat.
      ASSIGN COMPONENT 'WI_ID' OF STRUCTURE <line> TO <id>.
      IF sy-subrc <> 0 OR <id> IS INITIAL.
        CONTINUE.
      ENDIF.
      lv_id = <id>.
      ASSIGN COMPONENT 'WI_STAT' OF STRUCTURE <line> TO <stat>.
      IF <stat> IS ASSIGNED.
        lv_stat = <stat>.
      ENDIF.
      APPEND VALUE ty_open_wi( wi_id = lv_id wi_stat = lv_stat ) TO rt_open.
    ENDLOOP.
  ENDMETHOD.

  METHOD workitems.
    DATA lt_id TYPE STANDARD TABLE OF sww_wiid.
    DATA lt_type TYPE swfartwitp.
    DATA(lv_user) = COND syuname( WHEN iv_power = abap_true THEN space ELSE sy-uname ).
    APPEND VALUE #( sign = 'I' option = 'EQ' low = 'W' ) TO lt_type.
    DATA(lt_open) = open_worklist( iv_user = lv_user it_types = lt_type it_states = it_states ).
    LOOP AT lt_open INTO DATA(ls_open).
      APPEND ls_open-wi_id TO lt_id.
    ENDLOOP.

    GET TIME STAMP FIELD DATA(lv_now).
    LOOP AT lt_id INTO DATA(lv_wi).
      DATA(ls_head) = header_of( lv_wi ).
      IF ls_head-wi_id IS INITIAL OR ls_head-wi_type <> 'W'.
        CONTINUE.
      ENDIF.
      objects_of( EXPORTING iv_wiid = lv_wi IMPORTING ev_type = DATA(lv_type) ev_key = DATA(lv_key) ).
      " SWWWIHEAD has WI_CD/WI_CT and no latest-end or requested-end date/time, so the deadline stays initial.
      DATA lv_deadline TYPE timestampl.
      APPEND VALUE zevo_ce_workitem(
        workitemid = ls_head-wi_id
        workflowdefid = workflow_of( lv_wi )
        taskid = condense( |{ ls_head-wi_rh_task }| )
        tasktitle = ls_head-wi_text
        status = ls_head-wi_stat
        statustext = ls_head-wi_stat
        priority = ls_head-wi_prio
        createdat = as_stamp( iv_date = ls_head-wi_cd iv_time = ls_head-wi_ct )
        deadlineat = lv_deadline
        isoverdue = xsdbool( lv_deadline IS NOT INITIAL AND lv_deadline < lv_now
                     AND ( ls_head-wi_stat = 'READY' OR ls_head-wi_stat = 'SELECTED' ) )
        businessobjtype = lv_type
        businessobjkey = lv_key
        currentagent = agent_of( lv_wi ) ) TO rt_rows.
    ENDLOOP.
  ENDMETHOD.

  METHOD wapi_failed.
    IF iv_rc = 0.
      RETURN.
    ENDIF.
    rs_out = fail( iv_msgno = '012' ).
    LOOP AT it_msg ASSIGNING FIELD-SYMBOL(<msg>).
      ASSIGN COMPONENT 'MSGID' OF STRUCTURE <msg> TO FIELD-SYMBOL(<id>).
      ASSIGN COMPONENT 'MSGNO' OF STRUCTURE <msg> TO FIELD-SYMBOL(<no>).
      IF <id> IS ASSIGNED AND <no> IS ASSIGNED AND <id> IS NOT INITIAL.
        rs_out-msgid = <id>.
        rs_out-msgno = <no>.
        ASSIGN COMPONENT 'MSGV1' OF STRUCTURE <msg> TO FIELD-SYMBOL(<v1>).
        ASSIGN COMPONENT 'MSGV2' OF STRUCTURE <msg> TO FIELD-SYMBOL(<v2>).
        IF <v1> IS ASSIGNED.
          rs_out-msgv1 = <v1>.
        ENDIF.
        IF <v2> IS ASSIGNED.
          rs_out-msgv2 = <v2>.
        ENDIF.
        MESSAGE ID rs_out-msgid TYPE 'E' NUMBER rs_out-msgno WITH rs_out-msgv1 rs_out-msgv2 INTO rs_out-message.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD note_lines.
    IF strlen( iv_note ) > c_max_note.
      RETURN.
    ENDIF.
    DATA lv_off TYPE i.
    WHILE lv_off < strlen( iv_note ).
      DATA(lv_len) = strlen( iv_note ) - lv_off.
      IF lv_len > 255.
        lv_len = 255.
      ENDIF.
      APPEND CONV soli( iv_note+lv_off(lv_len) ) TO rt_lines.
      lv_off = lv_off + lv_len.
    ENDWHILE.
  ENDMETHOD.

  METHOD add_note.
    IF iv_note IS INITIAL.
      rv_ok = abap_true.
      RETURN.
    ENDIF.
    IF strlen( iv_note ) > c_max_note.
      RETURN.
    ENDIF.
    DATA ls_header TYPE swr_att_header.
    DATA lt_txt TYPE soli_tab.
    DATA lt_msg TYPE STANDARD TABLE OF swr_messag.
    DATA lv_rc TYPE i.
    ls_header-file_name = CONV swr_att_header-file_name( iv_name ).
    ls_header-file_type = 'T'.
    ls_header-language = sy-langu.
    lt_txt = note_lines( iv_note ).
    CALL FUNCTION 'SAP_WAPI_ATTACHMENT_ADD'
      EXPORTING
        workitem_id = iv_wiid
        att_header = ls_header
        do_commit = abap_false
      IMPORTING
        return_code = lv_rc
      TABLES
        att_txt = lt_txt
        message_lines = lt_msg
      EXCEPTIONS
        OTHERS = 1.
    rv_ok = xsdbool( sy-subrc = 0 AND lv_rc = 0 ).
  ENDMETHOD.

  METHOD power_touch.
    IF is_power( ) = abap_false OR in_personal( iv_wiid ) = abap_true.
      RETURN.
    ENDIF.
    log_event( iv_code = iv_code iv_id = |{ iv_wiid }/{ condense( workflow_of( iv_wiid ) ) }| ).
  ENDMETHOD.

  METHOD select_definitions.
    reset( ).
    require( iv_power = abap_true ).
    DATA(lt_rows) = definitions( ).
    IF field_used( iv_name = 'ACTIVEINBOXCOUNT' io_request = io_request ) = abap_true
      OR field_used( iv_name = 'READYCOUNT' io_request = io_request ) = abap_true
      OR field_used( iv_name = 'SELECTEDCOUNT' io_request = io_request ) = abap_true
      OR field_used( iv_name = 'STARTEDCOUNT' io_request = io_request ) = abap_true
      OR field_used( iv_name = 'ERRORCOUNT' io_request = io_request ) = abap_true.
      count_into( CHANGING ct_rows = lt_rows ).
    ENDIF.
    apply_query(
      EXPORTING io_request = io_request
                it_allowed = VALUE #( ( `WORKFLOWDEFID` ) ( `OBJECTSTATUS` ) ( `VALIDFROM` ) ( `VALIDTO` )
                                      ( `SEQUENCENUMBER` ) ( `SUBTYPE` ) ( `WORKFLOWNAME` ) ( `BUSINESSOBJTYPE` ) ( `EVENTNAME` )
                                      ( `ISFLEXIBLEWORKFLOW` ) ( `SCENARIOID` ) ( `ISTECHNICALLYSTARTABLE` )
                                      ( `ACTIVEINBOXCOUNT` ) ( `READYCOUNT` ) ( `SELECTEDCOUNT` ) ( `STARTEDCOUNT` ) ( `ERRORCOUNT` ) )
      IMPORTING ev_skip = DATA(lv_skip) ev_top = DATA(lv_top)
      CHANGING ct_rows = lt_rows ).
    io_response->set_total_number_of_records( lines( lt_rows ) ).
    slice( EXPORTING iv_skip = lv_skip iv_top = lv_top CHANGING ct_rows = lt_rows ).
    io_response->set_data( lt_rows ).
  ENDMETHOD.

  METHOD select_workitems.
    reset( ).
    require( ).
    DATA(lt_rows) = workitems( iv_power = is_power( ) it_states = state_filter( io_request ) ).
    apply_query(
      EXPORTING io_request = io_request
                it_allowed = VALUE #( ( `WORKITEMID` ) ( `WORKFLOWDEFID` ) ( `TASKID` ) ( `STATUS` )
                                      ( `BUSINESSOBJTYPE` ) ( `BUSINESSOBJKEY` ) ( `ISOVERDUE` ) ( `CURRENTAGENT` ) )
      IMPORTING ev_skip = DATA(lv_skip) ev_top = DATA(lv_top)
      CHANGING ct_rows = lt_rows ).
    io_response->set_total_number_of_records( lines( lt_rows ) ).
    slice( EXPORTING iv_skip = lv_skip iv_top = lv_top CHANGING ct_rows = lt_rows ).
    fill_decisions( CHANGING ct_rows = lt_rows ).
    io_response->set_data( lt_rows ).
  ENDMETHOD.

  METHOD select_container.
    reset( ).
    require( ).
    DATA(lt_filters) = filters_of( io_request ).
    READ TABLE lt_filters INTO DATA(ls_wi) WITH KEY name = 'WORKITEMID'.
    IF sy-subrc <> 0 OR ls_wi-range IS INITIAL.
      RAISE EXCEPTION TYPE zcx_zevo_wf EXPORTING textid = zcx_zevo_wf=>wiid_required.
    ENDIF.
    DATA lt_rows TYPE STANDARD TABLE OF zevo_ce_wi_container.
    LOOP AT ls_wi-range INTO DATA(ls_range).
      DATA(lv_id) = as_wiid( ls_range-low ).
      IF can_see( lv_id ) = abap_false.
        CONTINUE.
      ENDIF.
      DATA lt_cont TYPE STANDARD TABLE OF swr_cont.
      DATA lt_msg TYPE STANDARD TABLE OF swr_messag.
      CALL FUNCTION 'SAP_WAPI_READ_CONTAINER'
        EXPORTING workitem_id = lv_id language = sy-langu
        TABLES simple_container = lt_cont message_lines = lt_msg
        EXCEPTIONS OTHERS = 1.
      LOOP AT lt_cont INTO DATA(ls_cont).
        DATA(lv_name) = to_upper( condense( |{ ls_cont-element }| ) ).
        IF element_allowed( lv_name ) = abap_false.
          CONTINUE.
        ENDIF.
        APPEND VALUE zevo_ce_wi_container(
          workitemid = lv_id
          elementname = lv_name
          elementvalue = ls_cont-value ) TO lt_rows.
      ENDLOOP.
    ENDLOOP.
    apply_query(
      EXPORTING io_request = io_request
                it_allowed = VALUE #( ( `WORKITEMID` ) ( `ELEMENTNAME` ) )
      IMPORTING ev_skip = DATA(lv_skip) ev_top = DATA(lv_top)
      CHANGING ct_rows = lt_rows ).
    io_response->set_total_number_of_records( lines( lt_rows ) ).
    slice( EXPORTING iv_skip = lv_skip iv_top = lv_top CHANGING ct_rows = lt_rows ).
    io_response->set_data( lt_rows ).
  ENDMETHOD.

  METHOD select_attachments.
    reset( ).
    require( ).
    DATA(lt_filters) = filters_of( io_request ).
    READ TABLE lt_filters INTO DATA(ls_wi) WITH KEY name = 'WORKITEMID'.
    IF sy-subrc <> 0 OR ls_wi-range IS INITIAL.
      RAISE EXCEPTION TYPE zcx_zevo_wf EXPORTING textid = zcx_zevo_wf=>wiid_required.
    ENDIF.
    DATA lt_rows TYPE STANDARD TABLE OF zevo_ce_wi_attachment.
    TYPES:
      BEGIN OF ty_att,
        typeid TYPE sww_wi2obj-typeid,
        instid TYPE sww_wi2obj-instid,
      END OF ty_att.
    DATA lt_att TYPE STANDARD TABLE OF ty_att.
    DATA ls_att TYPE ty_att.
    LOOP AT ls_wi-range INTO DATA(ls_range).
      DATA(lv_id) = as_wiid( ls_range-low ).
      IF can_see( lv_id ) = abap_false.
        CONTINUE.
      ENDIF.
      CLEAR lt_att.
      SELECT typeid, instid
        FROM sww_wi2obj
        WHERE wi_id = @lv_id
          AND wi_reltype = '03'
          AND removed = @abap_false
        INTO CORRESPONDING FIELDS OF TABLE @lt_att.
      LOOP AT lt_att INTO ls_att WHERE instid IS NOT INITIAL.
        APPEND VALUE zevo_ce_wi_attachment(
          workitemid = lv_id
          attachmentid = condense( |{ ls_att-instid }| )
          filename = condense( |{ ls_att-typeid }| ) ) TO lt_rows.
      ENDLOOP.
    ENDLOOP.
    apply_query(
      EXPORTING io_request = io_request
                it_allowed = VALUE #( ( `WORKITEMID` ) ( `ATTACHMENTID` ) ( `FILENAME` ) )
      IMPORTING ev_skip = DATA(lv_skip) ev_top = DATA(lv_top)
      CHANGING ct_rows = lt_rows ).
    io_response->set_total_number_of_records( lines( lt_rows ) ).
    slice( EXPORTING iv_skip = lv_skip iv_top = lv_top CHANGING ct_rows = lt_rows ).
    io_response->set_data( lt_rows ).
  ENDMETHOD.

  METHOD read_substitutes.
    " This release requires SUBSTITUTED_OBJECT. USER alone is rejected.
    " Pass only parameters that exist on the active interface.
    SELECT *
      FROM fupararef
      WHERE funcname = 'SAP_WAPI_SUBSTITUTES_GET'
        AND r3state = 'A'
      INTO TABLE @DATA(lt_iface).
    IF lt_iface IS INITIAL.
      RAISE EXCEPTION TYPE zcx_zevo_wf
        EXPORTING textid = zcx_zevo_wf=>selection_unavailable
                  msgv1  = 'SAP_WAPI_SUBSTITUTES_GET'.
    ENDIF.

    TYPES:
      BEGIN OF ty_slot,
        name  TYPE fupararef-parameter,
        value TYPE REF TO data,
      END OF ty_slot.
    DATA lt_slot TYPE STANDARD TABLE OF ty_slot.
    DATA lt_parm TYPE abap_func_parmbind_tab.
    DATA ls_owner TYPE swragent.
    DATA lv_user TYPE syuname.
    DATA lv_langu TYPE sylangu.
    DATA lv_start TYPE dats.
    DATA lv_end TYPE dats.
    DATA lv_name TYPE fupararef-parameter.
    DATA lv_parm TYPE abap_parmname.
    DATA lv_kind LIKE abap_func_exporting.
    DATA lv_detail TYPE symsgv.
    DATA lr_val TYPE REF TO data.
    FIELD-SYMBOLS <list> TYPE ANY TABLE.
    FIELD-SYMBOLS <line> TYPE any.
    FIELD-SYMBOLS <agent> TYPE swragent.
    FIELD-SYMBOLS <probe> TYPE any.
    FIELD-SYMBOLS <user> TYPE any.
    ls_owner-otype = 'US'.
    ls_owner-objid = sy-uname.
    lv_user = sy-uname.
    lv_langu = sy-langu.
    lv_start = sy-datum.
    lv_end = '99991231'.

    LOOP AT lt_iface INTO DATA(ls_par) WHERE paramtype <> 'X'.
      lv_name = ls_par-parameter.
      CLEAR: lr_val, lv_kind.
      IF ls_par-paramtype = 'I' AND lv_name = 'SUBSTITUTED_OBJECT'.
        CREATE DATA lr_val TYPE swragent.
        ASSIGN lr_val->* TO <agent>.
        <agent> = ls_owner.
        lv_kind = abap_func_exporting.
      ELSEIF ls_par-paramtype = 'I' AND lv_name = 'USER'.
        GET REFERENCE OF lv_user INTO lr_val.
        lv_kind = abap_func_exporting.
      ELSEIF ls_par-paramtype = 'I' AND lv_name = 'LANGUAGE'.
        GET REFERENCE OF lv_langu INTO lr_val.
        lv_kind = abap_func_exporting.
      ELSEIF ls_par-paramtype = 'I' AND ( lv_name = 'START_DATE' OR lv_name = 'SUBST_BEGIN' ).
        GET REFERENCE OF lv_start INTO lr_val.
        lv_kind = abap_func_exporting.
      ELSEIF ls_par-paramtype = 'I' AND ( lv_name = 'END_DATE' OR lv_name = 'SUBST_END' ).
        GET REFERENCE OF lv_end INTO lr_val.
        lv_kind = abap_func_exporting.
      ELSEIF ls_par-paramtype = 'I' AND ls_par-optional = 'X'.
        CONTINUE.
      ELSEIF ls_par-structure IS INITIAL.
        lv_detail = CONV symsgv( lv_name ).
        RAISE EXCEPTION TYPE zcx_zevo_wf
          EXPORTING textid = zcx_zevo_wf=>selection_unavailable
                    msgv1  = lv_detail.
      ELSE.
        TRY.
            IF ls_par-paramtype = 'T'.
              CREATE DATA lr_val TYPE STANDARD TABLE OF (ls_par-structure).
            ELSE.
              CREATE DATA lr_val TYPE (ls_par-structure).
            ENDIF.
          CATCH cx_sy_create_data_error.
            lv_detail = CONV symsgv( lv_name ).
            RAISE EXCEPTION TYPE zcx_zevo_wf
              EXPORTING textid = zcx_zevo_wf=>selection_unavailable
                        msgv1  = lv_detail.
        ENDTRY.
        IF ls_par-paramtype = 'T'.
          lv_kind = abap_func_tables.
        ELSEIF ls_par-paramtype = 'C'.
          lv_kind = abap_func_changing.
        ELSEIF ls_par-paramtype = 'E'.
          lv_kind = abap_func_importing.
        ELSE.
          lv_kind = abap_func_exporting.
        ENDIF.
      ENDIF.
      IF lr_val IS NOT BOUND.
        lv_detail = CONV symsgv( lv_name ).
        RAISE EXCEPTION TYPE zcx_zevo_wf
          EXPORTING textid = zcx_zevo_wf=>selection_unavailable
                    msgv1  = lv_detail.
      ENDIF.
      lv_parm = lv_name.
      INSERT VALUE #( name = lv_parm kind = lv_kind value = lr_val ) INTO TABLE lt_parm.
      IF ls_par-paramtype = 'T'.
        APPEND VALUE #( name = lv_name value = lr_val ) TO lt_slot.
      ENDIF.
    ENDLOOP.

    TRY.
        CALL FUNCTION 'SAP_WAPI_SUBSTITUTES_GET'
          PARAMETER-TABLE lt_parm
          EXCEPTIONS
            OTHERS = 1.
      CATCH cx_root INTO DATA(lx_call).
        IF lx_call IS INSTANCE OF cx_sy_dyn_call_parameter_error.
          lv_detail = CONV symsgv( CAST cx_sy_dyn_call_parameter_error( lx_call )->parameter ).
        ENDIF.
        IF lv_detail IS INITIAL.
          lv_detail = CONV symsgv( lx_call->get_text( ) ).
        ENDIF.
        RAISE EXCEPTION TYPE zcx_zevo_wf
          EXPORTING textid   = zcx_zevo_wf=>selection_unavailable
                    previous = lx_call
                    msgv1    = lv_detail.
    ENDTRY.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zcx_zevo_wf
        EXPORTING textid = zcx_zevo_wf=>selection_unavailable
                  msgv1  = 'SAP_WAPI_SUBSTITUTES_GET'.
    ENDIF.

    DATA lr_subs TYPE REF TO data.
    READ TABLE lt_slot INTO DATA(ls_slot) WITH KEY name = 'SUBSTITUTES'.
    IF sy-subrc = 0.
      lr_subs = ls_slot-value.
    ELSE.
      LOOP AT lt_slot INTO ls_slot.
        ASSIGN ls_slot-value->* TO <list>.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.
        CREATE DATA lr_val LIKE LINE OF <list>.
        ASSIGN lr_val->* TO <line>.
        ASSIGN COMPONENT 'OBJID' OF STRUCTURE <line> TO <probe>.
        IF sy-subrc <> 0.
          ASSIGN COMPONENT 'SUBSTITUTE' OF STRUCTURE <line> TO <probe>.
        ENDIF.
        IF sy-subrc = 0.
          lr_subs = ls_slot-value.
          EXIT.
        ENDIF.
      ENDLOOP.
    ENDIF.
    IF lr_subs IS NOT BOUND.
      RAISE EXCEPTION TYPE zcx_zevo_wf
        EXPORTING textid = zcx_zevo_wf=>selection_unavailable
                  msgv1  = 'SUBSTITUTES'.
    ENDIF.
    ASSIGN lr_subs->* TO <list>.

    DATA lv_uid TYPE syuname.
    DATA lv_profile TYPE zevo_ce_substitution-profile.
    DATA lv_from TYPE dats.
    DATA lv_to TYPE dats.
    DATA lv_full TYPE zevo_ce_substitution-substitutefullname.
    DATA lv_active TYPE abap_bool.
    DATA lv_kindc TYPE c LENGTH 1.
    LOOP AT <list> ASSIGNING <line>.
      CLEAR: lv_uid, lv_profile, lv_from, lv_to, lv_full, lv_active.
      UNASSIGN: <probe>.
      ASSIGN COMPONENT 'SUBSTITUTE' OF STRUCTURE <line> TO <user>.
      IF sy-subrc = 0.
        DESCRIBE FIELD <user> TYPE lv_kindc.
        IF lv_kindc = 'u' OR lv_kindc = 'v'.
          ASSIGN COMPONENT 'OBJID' OF STRUCTURE <user> TO <probe>.
          IF sy-subrc = 0.
            lv_uid = <probe>.
          ENDIF.
        ELSE.
          lv_uid = <user>.
        ENDIF.
      ENDIF.
      IF lv_uid IS INITIAL.
        UNASSIGN <probe>.
        ASSIGN COMPONENT 'SUB_USER' OF STRUCTURE <line> TO <probe>.
        IF sy-subrc = 0.
          lv_uid = <probe>.
        ENDIF.
      ENDIF.
      IF lv_uid IS INITIAL.
        DATA lv_use_objid TYPE abap_bool.
        CLEAR lv_use_objid.
        UNASSIGN <probe>.
        ASSIGN COMPONENT 'OTYPE' OF STRUCTURE <line> TO <probe>.
        IF sy-subrc <> 0.
          lv_use_objid = abap_true.
        ELSEIF <probe> IS INITIAL OR <probe> = 'US'.
          lv_use_objid = abap_true.
        ENDIF.
        IF lv_use_objid = abap_true.
          UNASSIGN <probe>.
          ASSIGN COMPONENT 'OBJID' OF STRUCTURE <line> TO <probe>.
          IF sy-subrc = 0.
            lv_uid = <probe>.
          ENDIF.
        ENDIF.
      ENDIF.
      lv_uid = to_upper( condense( |{ lv_uid }| ) ).
      IF lv_uid IS INITIAL.
        CONTINUE.
      ENDIF.
      UNASSIGN <probe>.
      ASSIGN COMPONENT 'PROFILE' OF STRUCTURE <line> TO <probe>.
      IF sy-subrc = 0.
        lv_profile = to_upper( condense( |{ <probe> }| ) ).
      ENDIF.
      UNASSIGN <probe>.
      ASSIGN COMPONENT 'DATE_BEGIN' OF STRUCTURE <line> TO <probe>.
      IF sy-subrc <> 0.
        ASSIGN COMPONENT 'BEGIN_DATE' OF STRUCTURE <line> TO <probe>.
      ENDIF.
      IF sy-subrc <> 0.
        ASSIGN COMPONENT 'BEGDA' OF STRUCTURE <line> TO <probe>.
      ENDIF.
      IF sy-subrc = 0.
        DESCRIBE FIELD <probe> TYPE lv_kindc.
        IF lv_kindc = 'D' OR lv_kindc = 'C' OR lv_kindc = 'N'.
          lv_from = <probe>.
        ENDIF.
      ENDIF.
      UNASSIGN <probe>.
      ASSIGN COMPONENT 'DATE_END' OF STRUCTURE <line> TO <probe>.
      IF sy-subrc <> 0.
        ASSIGN COMPONENT 'END_DATE' OF STRUCTURE <line> TO <probe>.
      ENDIF.
      IF sy-subrc <> 0.
        ASSIGN COMPONENT 'ENDDA' OF STRUCTURE <line> TO <probe>.
      ENDIF.
      IF sy-subrc = 0.
        DESCRIBE FIELD <probe> TYPE lv_kindc.
        IF lv_kindc = 'D' OR lv_kindc = 'C' OR lv_kindc = 'N'.
          lv_to = <probe>.
        ENDIF.
      ENDIF.
      UNASSIGN <probe>.
      ASSIGN COMPONENT 'FULLNAME' OF STRUCTURE <line> TO <probe>.
      IF sy-subrc <> 0.
        ASSIGN COMPONENT 'NAME' OF STRUCTURE <line> TO <probe>.
      ENDIF.
      IF sy-subrc = 0.
        DESCRIBE FIELD <probe> TYPE lv_kindc.
        IF lv_kindc = 'C' OR lv_kindc = 'g'.
          lv_full = <probe>.
        ENDIF.
      ENDIF.
      UNASSIGN <probe>.
      ASSIGN COMPONENT 'ACTIVE' OF STRUCTURE <line> TO <probe>.
      IF sy-subrc = 0.
        IF <probe> IS NOT INITIAL.
          lv_active = abap_true.
        ENDIF.
      ENDIF.
      APPEND VALUE zevo_ce_substitution(
        substituteuser = lv_uid
        profile = lv_profile
        validfrom = lv_from
        validto = lv_to
        substitutefullname = lv_full
        isactive = lv_active ) TO rt_rows.
      UNASSIGN <user>.
    ENDLOOP.
  ENDMETHOD.

  METHOD select_substitutions.
    reset( ).
    require( ).
    DATA(lt_rows) = read_substitutes( ).
    apply_query(
      EXPORTING io_request = io_request
                it_allowed = VALUE #( ( `SUBSTITUTEUSER` ) ( `PROFILE` ) ( `VALIDFROM` ) ( `ISACTIVE` ) )
      IMPORTING ev_skip = DATA(lv_skip) ev_top = DATA(lv_top)
      CHANGING ct_rows = lt_rows ).
    io_response->set_total_number_of_records( lines( lt_rows ) ).
    slice( EXPORTING iv_skip = lv_skip iv_top = lv_top CHANGING ct_rows = lt_rows ).
    io_response->set_data( lt_rows ).
  ENDMETHOD.

  METHOD start_workflow.
    reset( ).
    IF is_power( ) = abap_false.
      log_event( iv_code = 'AUTH_REJECT' iv_id = |{ condense( iv_workflow ) }| ).
      rs_out = fail( iv_msgno = '001' ).
      RETURN.
    ENDIF.
    DATA(lv_wf) = CONV zevo_ce_wf_definition-workflowdefid( to_upper( condense( iv_workflow ) ) ).
    DATA(lt_def) = definitions( ).
    READ TABLE lt_def INTO DATA(ls_def) WITH KEY
      workflowdefid = lv_wf
      objectstatus = iv_status
      validfrom = iv_valid_from
      validto = iv_valid_to
      sequencenumber = iv_seqnr
      subtype = iv_subtype.
    IF sy-subrc <> 0 OR ls_def-istechnicallystartable = abap_false.
      log_event( iv_code = 'START_REJECT' iv_id = |{ condense( lv_wf ) }| ).
      rs_out = fail( iv_msgno = '003' iv_v1 = |{ condense( lv_wf ) }| ).
      RETURN.
    ENDIF.
    IF strlen( iv_note ) > c_max_note.
      rs_out = fail( iv_msgno = '016' ).
      RETURN.
    ENDIF.
    DATA lt_cont TYPE STANDARD TABLE OF swr_cont.
    DATA lt_in TYPE tt_element.
    lt_in = it_elements.
    IF iv_object_key IS NOT INITIAL.
      APPEND VALUE ty_element( name = 'BUSINESS_OBJ_KEY' value = iv_object_key ) TO lt_in.
    ENDIF.
    LOOP AT lt_in INTO DATA(ls_el).
      IF element_allowed( ls_el-name ) = abap_false.
        log_event( iv_code = 'ELEMENT_REJECT' iv_id = |{ condense( lv_wf ) }| ).
        rs_out = fail( iv_msgno = '004' ).
        RETURN.
      ENDIF.
      IF strlen( ls_el-value ) > c_max_value.
        rs_out = fail( iv_msgno = '015' ).
        RETURN.
      ENDIF.
      APPEND VALUE swr_cont(
        element = CONV swr_cont-element( to_upper( condense( ls_el-name ) ) )
        value = CONV swr_cont-value( ls_el-value ) ) TO lt_cont.
    ENDLOOP.
    DATA lt_msg TYPE STANDARD TABLE OF swr_messag.
    DATA lv_rc TYPE i.
    DATA lv_new TYPE sww_wiid.
    DATA lv_task TYPE swr_struct-task.
    lv_task = lv_wf.
    CALL FUNCTION 'SAP_WAPI_START_WORKFLOW'
      EXPORTING
        task = lv_task
        language = sy-langu
        do_commit = abap_false
        user = sy-uname
      IMPORTING
        return_code = lv_rc
        workitem_id = lv_new
      TABLES
        input_container = lt_cont
        message_lines = lt_msg
      EXCEPTIONS
        OTHERS = 1.
    IF sy-subrc <> 0 OR lv_rc <> 0.
      rs_out = wapi_failed( it_msg = lt_msg iv_rc = COND #( WHEN lv_rc = 0 THEN 1 ELSE lv_rc ) ).
      RETURN.
    ENDIF.
    add_note( iv_wiid = lv_new iv_name = 'INITIATOR_NOTE.TXT' iv_note = iv_note ).
    rs_out = done( iv_msgno = '018' iv_v1 = |{ condense( lv_wf ) }| iv_wiid = lv_new ).
  ENDMETHOD.

  METHOD complete_decision.
    reset( ).
    DATA(lv_id) = as_wiid( iv_wiid ).
    rs_out = ensure_action( lv_id ).
    IF rs_out-ok = abap_false.
      RETURN.
    ENDIF.
    DATA(ls_head) = header_of( lv_id ).
    IF ls_head-wi_stat <> 'READY' AND ls_head-wi_stat <> 'SELECTED' AND ls_head-wi_stat <> 'STARTED'.
      rs_out = fail( iv_msgno = '008' iv_v1 = |{ lv_id }| ).
      RETURN.
    ENDIF.
    DATA(lv_json) = decision_json( lv_id ).
    IF lv_json IS INITIAL.
      rs_out = fail( iv_msgno = '013' iv_v1 = |{ lv_id }| ).
      RETURN.
    ENDIF.
    DATA(lv_key) = CONV zevo_a_decision_in-decisionkey( to_upper( condense( iv_key ) ) ).
    IF lv_key IS INITIAL OR lv_json NS |"{ condense( lv_key ) }"|.
      rs_out = fail( iv_msgno = '005' ).
      RETURN.
    ENDIF.
    IF add_note( iv_wiid = lv_id iv_name = 'DECISION_NOTE.TXT' iv_note = iv_note ) = abap_false.
      rs_out = fail( iv_msgno = COND #( WHEN strlen( iv_note ) > c_max_note THEN '016' ELSE '012' ) ).
      RETURN.
    ENDIF.
    DATA lt_msg TYPE STANDARD TABLE OF swr_messag.
    DATA lv_rc TYPE i.
    CALL FUNCTION 'SAP_WAPI_DECISION_COMPLETE'
      EXPORTING
        workitem_id = lv_id
        language = sy-langu
        user = sy-uname
        decision_key = lv_key
        do_commit = abap_false
      IMPORTING
        return_code = lv_rc
      TABLES
        message_lines = lt_msg
      EXCEPTIONS
        OTHERS = 1.
    IF sy-subrc <> 0 OR lv_rc <> 0.
      rs_out = wapi_failed( it_msg = lt_msg iv_rc = COND #( WHEN lv_rc = 0 THEN 1 ELSE lv_rc ) ).
      RETURN.
    ENDIF.
    power_touch( iv_code = 'POWER_DECISION' iv_wiid = lv_id ).
    rs_out = done( iv_msgno = '019' iv_v1 = |{ lv_id }| iv_wiid = lv_id ).
  ENDMETHOD.

  METHOD reserve_workitem.
    reset( ).
    DATA(lv_id) = as_wiid( iv_wiid ).
    rs_out = ensure_action( lv_id ).
    IF rs_out-ok = abap_false.
      RETURN.
    ENDIF.
    IF header_of( lv_id )-wi_stat <> 'READY'.
      rs_out = fail( iv_msgno = '008' iv_v1 = |{ lv_id }| ).
      RETURN.
    ENDIF.
    DATA lt_msg TYPE STANDARD TABLE OF swr_messag.
    DATA lv_rc TYPE i.
    CALL FUNCTION 'SAP_WAPI_RESERVE_WORKITEM'
      EXPORTING workitem_id = lv_id user = sy-uname language = sy-langu do_commit = abap_false
      IMPORTING return_code = lv_rc
      TABLES message_lines = lt_msg
      EXCEPTIONS OTHERS = 1.
    IF sy-subrc <> 0 OR lv_rc <> 0.
      rs_out = wapi_failed( it_msg = lt_msg iv_rc = COND #( WHEN lv_rc = 0 THEN 1 ELSE lv_rc ) ).
      RETURN.
    ENDIF.
    power_touch( iv_code = 'POWER_RESERVE' iv_wiid = lv_id ).
    rs_out = done( iv_msgno = '019' iv_v1 = |{ lv_id }| iv_wiid = lv_id ).
  ENDMETHOD.

  METHOD put_back_workitem.
    reset( ).
    DATA(lv_id) = as_wiid( iv_wiid ).
    rs_out = ensure_action( lv_id ).
    IF rs_out-ok = abap_false.
      RETURN.
    ENDIF.
    IF header_of( lv_id )-wi_stat <> 'SELECTED'.
      rs_out = fail( iv_msgno = '008' iv_v1 = |{ lv_id }| ).
      RETURN.
    ENDIF.
    DATA lt_msg TYPE STANDARD TABLE OF swr_messag.
    DATA lv_rc TYPE i.
    CALL FUNCTION 'SAP_WAPI_PUT_BACK_WORKITEM'
      EXPORTING workitem_id = lv_id user = sy-uname language = sy-langu do_commit = abap_false
      IMPORTING return_code = lv_rc
      TABLES message_lines = lt_msg
      EXCEPTIONS OTHERS = 1.
    IF sy-subrc <> 0 OR lv_rc <> 0.
      rs_out = wapi_failed( it_msg = lt_msg iv_rc = COND #( WHEN lv_rc = 0 THEN 1 ELSE lv_rc ) ).
      RETURN.
    ENDIF.
    power_touch( iv_code = 'POWER_PUTBACK' iv_wiid = lv_id ).
    rs_out = done( iv_msgno = '019' iv_v1 = |{ lv_id }| iv_wiid = lv_id ).
  ENDMETHOD.

  METHOD forward_workitem.
    reset( ).
    DATA(lv_id) = as_wiid( iv_wiid ).
    rs_out = ensure_action( lv_id ).
    IF rs_out-ok = abap_false.
      RETURN.
    ENDIF.
    DATA(ls_head) = header_of( lv_id ).
    IF ls_head-wi_stat <> 'READY' AND ls_head-wi_stat <> 'SELECTED'.
      rs_out = fail( iv_msgno = '008' iv_v1 = |{ lv_id }| ).
      RETURN.
    ENDIF.
    DATA(lv_target) = CONV syuname( to_upper( condense( iv_target ) ) ).
    IF lv_target IS INITIAL.
      rs_out = fail( iv_msgno = '017' ).
      RETURN.
    ENDIF.
    IF dialog_user_ok( lv_target ) = abap_false.
      rs_out = fail( iv_msgno = '006' iv_v1 = |{ condense( lv_target ) }| ).
      RETURN.
    ENDIF.
    IF add_note( iv_wiid = lv_id iv_name = 'FORWARD_NOTE.TXT' iv_note = iv_note ) = abap_false.
      rs_out = fail( iv_msgno = COND #( WHEN strlen( iv_note ) > c_max_note THEN '016' ELSE '012' ) ).
      RETURN.
    ENDIF.
    DATA lt_agents TYPE STANDARD TABLE OF swragent.
    DATA lt_msg TYPE STANDARD TABLE OF swr_messag.
    DATA lv_rc TYPE i.
    APPEND VALUE swragent( otype = 'US' objid = CONV swragent-objid( lv_target ) ) TO lt_agents.
    CALL FUNCTION 'SAP_WAPI_FORWARD_WORKITEM'
      EXPORTING
        workitem_id = lv_id
        language = sy-langu
        do_commit = abap_false
        current_user = sy-uname
      IMPORTING
        return_code = lv_rc
      TABLES
        user_ids = lt_agents
        message_lines = lt_msg
      EXCEPTIONS
        OTHERS = 1.
    IF sy-subrc <> 0 OR lv_rc <> 0.
      rs_out = fail( iv_msgno = '007' iv_v1 = |{ lv_id }| ).
      RETURN.
    ENDIF.
    power_touch( iv_code = 'POWER_FORWARD' iv_wiid = lv_id ).
    rs_out = done( iv_msgno = '019' iv_v1 = |{ lv_id }| iv_wiid = lv_id ).
  ENDMETHOD.

  METHOD create_substitution.
    reset( ).
    IF is_task( ) = abap_false.
      log_event( iv_code = 'AUTH_REJECT' iv_id = 'SUBST' ).
      rs_out = fail( iv_msgno = '001' ).
      RETURN.
    ENDIF.
    DATA(lv_user) = CONV syuname( to_upper( condense( iv_substitute ) ) ).
    DATA(lv_profile) = CONV zevo_ce_substitution-profile( to_upper( condense( iv_profile ) ) ).
    IF lv_user = sy-uname.
      rs_out = fail( iv_msgno = '010' ).
      RETURN.
    ENDIF.
    IF dialog_user_ok( lv_user ) = abap_false.
      rs_out = fail( iv_msgno = '006' iv_v1 = |{ condense( lv_user ) }| ).
      RETURN.
    ENDIF.
    IF iv_valid_from IS INITIAL OR iv_valid_to IS INITIAL OR iv_valid_to < iv_valid_from.
      rs_out = fail( iv_msgno = '009' ).
      RETURN.
    ENDIF.
    DATA lt_msg TYPE STANDARD TABLE OF swr_messag.
    DATA lv_rc TYPE i.
    DATA ls_owner TYPE swragent.
    DATA ls_sub TYPE swragent.
    DATA lv_begin TYPE swr_substbegin.
    DATA lv_end TYPE swr_substend.
    DATA lv_prof TYPE swr_substprof.
    DATA lv_act TYPE swr_substactive.
    ls_owner-otype = 'US'.
    ls_owner-objid = sy-uname.
    ls_sub-otype = 'US'.
    ls_sub-objid = lv_user.
    lv_begin = iv_valid_from.
    lv_end = iv_valid_to.
    lv_prof = lv_profile.
    lv_act = iv_active.
    CALL FUNCTION 'SAP_WAPI_SUBSTITUTE_MAINTAIN'
      EXPORTING
        substituted_object = ls_owner
        substitute = ls_sub
        subst_begin = lv_begin
        subst_end = lv_end
        subst_profile = lv_prof
        subst_active = lv_act
      IMPORTING
        return_code = lv_rc
      TABLES
        message_lines = lt_msg
      EXCEPTIONS
        OTHERS = 1.
    IF sy-subrc <> 0 OR lv_rc <> 0.
      rs_out = wapi_failed( it_msg = lt_msg iv_rc = COND #( WHEN lv_rc = 0 THEN 1 ELSE lv_rc ) ).
      RETURN.
    ENDIF.
    rs_out = done( iv_msgno = '022' iv_v1 = |{ condense( lv_user ) }| ).
  ENDMETHOD.

  METHOD delete_substitution.
    reset( ).
    IF is_task( ) = abap_false.
      log_event( iv_code = 'AUTH_REJECT' iv_id = 'SUBST' ).
      rs_out = fail( iv_msgno = '001' ).
      RETURN.
    ENDIF.
    DATA(lv_user) = CONV syuname( to_upper( condense( iv_substitute ) ) ).
    DATA(lv_profile) = CONV zevo_ce_substitution-profile( to_upper( condense( iv_profile ) ) ).
    DATA lt_msg TYPE STANDARD TABLE OF swr_messag.
    DATA lv_end TYPE dats.
    DATA lv_found TYPE abap_bool.
    DATA lt_rows TYPE tt_substitution.
    TRY.
        lt_rows = read_substitutes( ).
      CATCH zcx_zevo_wf INTO DATA(lx_sub).
        rs_out = fail( iv_msgno = '021' iv_v1 = |{ lx_sub->msgv1 }| ).
        RETURN.
    ENDTRY.
    LOOP AT lt_rows INTO DATA(ls_row)
      WHERE substituteuser = lv_user
        AND profile = lv_profile
        AND validfrom = iv_valid_from.
      lv_found = abap_true.
      lv_end = ls_row-validto.
      EXIT.
    ENDLOOP.
    IF lv_found = abap_false.
      rs_out = fail( iv_msgno = '012' ).
      RETURN.
    ENDIF.
    CLEAR lt_msg.
    DATA lv_rc TYPE i.
    DATA ls_owner TYPE swragent.
    DATA lt_subs TYPE STANDARD TABLE OF swragent.
    DATA lv_begin TYPE swr_substbegin.
    DATA lv_subst_end TYPE swr_substend.
    ls_owner-otype = 'US'.
    ls_owner-objid = sy-uname.
    APPEND VALUE swragent( otype = 'US' objid = lv_user ) TO lt_subs.
    lv_begin = iv_valid_from.
    lv_subst_end = lv_end.
    CALL FUNCTION 'SAP_WAPI_SUBSTITUTE_DELETE'
      EXPORTING
        substituted_object = ls_owner
        start_date = lv_begin
        end_date = lv_subst_end
      IMPORTING
        return_code = lv_rc
      TABLES
        substitutes = lt_subs
        message_lines = lt_msg
      EXCEPTIONS
        OTHERS = 1.
    IF sy-subrc <> 0 OR lv_rc <> 0.
      rs_out = wapi_failed( it_msg = lt_msg iv_rc = COND #( WHEN lv_rc = 0 THEN 1 ELSE lv_rc ) ).
      RETURN.
    ENDIF.
    rs_out = done( iv_msgno = '023' iv_v1 = |{ condense( iv_substitute ) }| ).
  ENDMETHOD.

ENDCLASS.
