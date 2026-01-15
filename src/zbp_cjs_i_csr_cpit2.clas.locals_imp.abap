CLASS lhc_CSR_Cockpit2 DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    CONSTANTS: gc_adm TYPE zjs_de_csr_auth VALUE 'ADM',
               gc_mdt TYPE zjs_de_csr_auth VALUE 'MDT',
               gc_asg TYPE zjs_de_csr_auth VALUE 'ASG',
               gc_ext TYPE zjs_de_csr_auth VALUE 'EXT'.

    CONSTANTS: gc_closed     TYPE c LENGTH 2 VALUE 'H6',
               gc_cancelled  TYPE c LENGTH 2 VALUE 'H7',
               gc_status_new TYPE c LENGTH 2 VALUE 'H1'.



    METHODS generaterequest FOR MODIFY
      IMPORTING keys FOR ACTION csr_cockpit2~generaterequest RESULT result.

    METHODS simulatechange FOR MODIFY
      IMPORTING keys FOR ACTION csr_cockpit2~simulatechange RESULT result.

    "!Dummy action: Frontend will present a button to call managed "Create" action of "CS Request (header)" entity
    METHODS createrequest FOR MODIFY
      IMPORTING keys FOR ACTION csr_cockpit2~createrequest.

    METHODS initadmin
      EXPORTING
        es_admin TYPE zsjs_st_csr_admin.

    METHODS initrequesth
      IMPORTING
                VALUE(iv_werks)            TYPE werks_d
                VALUE(iv_access_indicator) TYPE zjs_de_csr_auth
      EXPORTING es_csr_head                TYPE zdjs_csr_head.

    METHODS initrequesti
      IMPORTING
                VALUE(iv_id)    TYPE sysuuid_x16
                VALUE(iv_matnr) TYPE matnr
                VALUE(iv_mmsta) TYPE zjs_de_matstatus
      EXPORTING es_csr_item     TYPE zdjs_csr_item.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR csr_cockpit2 RESULT result.

    METHODS read FOR READ
      IMPORTING keys FOR READ csr_cockpit2 RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK csr_cockpit2.
* METHODS displaylog FOR MODIFY
* IMPORTING keys FOR ACTION csr_cockpit2~displaylog.
    METHODS masschange FOR MODIFY
      IMPORTING keys FOR ACTION csr_cockpit2~masschange RESULT result.
    METHODS clearresults FOR MODIFY
      IMPORTING keys FOR ACTION csr_cockpit2~clearresults RESULT result.



ENDCLASS.

CLASS lhc_CSR_Cockpit2 IMPLEMENTATION.

  METHOD get_instance_authorizations.                       "#EC NEEDED
  ENDMETHOD.

  METHOD read.                                              "#EC NEEDED
  ENDMETHOD.

  METHOD lock.                                              "#EC NEEDED
  ENDMETHOD.

  "-----------------------------------------------------------------{ METHOD generaterequest. }
  METHOD generaterequest.
    "SGUTIER7 15:33:19 ----------{ obtain profile of current user for each plant
    TYPES:
      BEGIN OF lty_s_plant_control,
        werks               TYPE werks_d,
        is_master_data_team TYPE abap_bool,
        is_admin            TYPE abap_bool,
        is_external         TYPE abap_bool,
        csrequest           TYPE zdjs_csr_head,
        current_entries     TYPE int2,
      END OF lty_s_plant_control.
    DATA:
    lt_plant_control TYPE STANDARD TABLE OF lty_s_plant_control.

    lt_plant_control = CORRESPONDING #( keys ).
    SORT lt_plant_control BY werks.
    DELETE ADJACENT DUPLICATES FROM lt_plant_control COMPARING werks.

    LOOP AT lt_plant_control ASSIGNING FIELD-SYMBOL(<ls_plant_control>).

      "SGUTIER7 18:07:59 ----------{ determine if current user is MDT or external
      "current user=MDT? -> open
      "current user->EXT -> draft
      SELECT FROM zcjs_r_csr_auth_data( p_werks = @<ls_plant_control>-werks )
      FIELDS accessindicator, MAX( priority ) AS priority
      GROUP BY accessindicator
      INTO TABLE @DATA(lt_profiles).   "#EC CI_SEL_NESTED "#EC CI_SUBRC

      IF line_exists( lt_profiles[ accessindicator = gc_adm ] ).
        <ls_plant_control>-is_admin = abap_true.
      ELSE.
        <ls_plant_control>-is_admin = abap_false.
      ENDIF.

      IF line_exists( lt_profiles[ accessindicator = gc_mdt ] ).
        <ls_plant_control>-is_master_data_team = abap_true.
      ELSE.
        <ls_plant_control>-is_master_data_team = abap_false.
      ENDIF.

      IF line_exists( lt_profiles[ accessindicator = gc_ext ] ).
        <ls_plant_control>-is_external = abap_true.
      ELSE.
        <ls_plant_control>-is_external = abap_false.
      ENDIF.
      "SGUTIER7 18:07:59 ----------} determine if current user is MDT or external

    ENDLOOP."LOOP AT lt_keys_plants ASSIGNING FIELD-SYMBOL(<ls_keys_plants>).
    "SGUTIER7 15:33:19 ----------} obtain profile of current user for each plant



    "SGUTIER7 15:55:20 ----------{ send error message for non authorized entries
    DATA lt_keys LIKE keys.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_keys>).
      IF lt_plant_control[ werks = <ls_keys>-werks ]-is_admin = abap_true
      OR lt_plant_control[ werks = <ls_keys>-werks ]-is_master_data_team = abap_true
      OR lt_plant_control[ werks = <ls_keys>-werks ]-is_external = abap_true.
        APPEND <ls_keys> TO lt_keys.
      ELSE.
        MESSAGE i201(zjs_msg_gap33) WITH <ls_keys>-werks INTO DATA(lv_msg). "You are not authorized for plant &1
        APPEND VALUE #(
        %key = <ls_keys>-%key
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
        ) TO reported-csr_cockpit2.
      ENDIF.
    ENDLOOP."LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_keys>).
    "SGUTIER7 15:55:20 ----------} send error message for non authorized entries

    "SGUTIER7 16:11:50 ----------{ validate and exclude entries with ongoing changes/already taken
    "get potential ongoing changes to exclude ongoing changes from set
    CHECK lt_keys IS NOT INITIAL.

    "this is an unmanaged scenario and read is not implemented
    SELECT FROM zcjs_i_csr_cpit2
        FIELDS matnr, werks, csrnr, mmsta, csrhstatus
        FOR ALL ENTRIES IN @lt_keys
        WHERE matnr = @lt_keys-matnr
        AND werks = @lt_keys-werks
        INTO TABLE @DATA(lt_ongoing).  "#EC CI_SEL_NESTED "#EC CI_SUBRC



    "check item is not been already in process (ignore and issue warning message)
    CHECK lt_ongoing IS NOT INITIAL.
    LOOP AT lt_keys ASSIGNING <ls_keys>.

      DATA(lv_csrnr) = lt_ongoing[ matnr = <ls_keys>-matnr werks = <ls_keys>-werks ]-csrnr.
      DATA(lv_status) = lt_ongoing[ matnr = <ls_keys>-matnr werks = <ls_keys>-werks ]-csrhstatus.
      IF lv_csrnr IS NOT INITIAL
          AND lv_status NE gc_closed
          AND lv_status NE gc_cancelled
          AND lv_status NE gc_status_new.

        DATA(lv_aux) = |{ lv_csrnr ALPHA = OUT }|.
        APPEND VALUE #(
        %key = <ls_keys>-%key

        %msg = new_message( id = 'zjs_msg_gap33'
                            number = 202 "&1 already exists in request &2.
                            severity = if_abap_behv_message=>severity-information
                            v1 = <ls_keys>-matnr
                            v2 = lv_aux ) ) TO reported-csr_cockpit2.

        DELETE lt_keys.

      ENDIF."IF lv_csrnr IS NOT INITIAL AND lv_status NE gc_closed AND NE gc_cancelled AND NE gc_status_new.

    ENDLOOP."LOOP AT lt_keys ASSIGNING <ls_keys>.
    "SGUTIER7 16:11:50 ----------} validate and exclude entries with ongoing changes/already taken

    "SGUTIER7 16:42:14 ----------{ bring maximum item count for one request with ZCL_CA_PARAMS
    "there is a limit for the number of items within a request
    CHECK lt_keys IS NOT INITIAL.
*        CONSTANTS : lc_proc_area TYPE zca_de_proc_area VALUE 'PLM',
    CONSTANTS : lc_proc_area  TYPE c LENGTH 3 VALUE 'PLM',
                lc_dev_id     TYPE c LENGTH 20 VALUE 'GAP33',
                lc_identifier TYPE c LENGTH 10 VALUE 'MAX_ITEMS'.
    TRY.
        DATA(lr_parameters) = NEW zcl_js_ca_params( im_proc_area = lc_proc_area
        im_dev_id = lc_dev_id
        im_identifier = lc_identifier ).
        DATA: lv_top_entries TYPE int2.
        IF lr_parameters->check_validity( ) EQ abap_true.
          DATA(lt_params) = lr_parameters->get_param( ).
          READ TABLE lt_params ASSIGNING FIELD-SYMBOL(<ls_params>) INDEX 1.
          IF sy-subrc IS INITIAL.
            lv_top_entries = <ls_params>-parameter1.
          ENDIF.
        ENDIF."IF lr_parameters->check_validity( ) EQ abap_true.
      CATCH zcx_ca_exceptions .
        MESSAGE i217(zjs_msg_gap33) INTO lv_msg. "Program error: Failed access to configuration parameters.
        APPEND VALUE #(
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
        ) TO reported-csr_cockpit2.
        CLEAR lt_keys.
    ENDTRY.

    IF lv_top_entries IS INITIAL.

      MESSAGE i203(zjs_msg_gap33) INTO lv_msg. "Program error: Missing parameter MAX_ITEMS.
      APPEND VALUE #(
      %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
      ) TO reported-csr_cockpit2.
      CLEAR lt_keys.

    ENDIF."IF lv_top_entries IS INITIAL.
    "SGUTIER7 16:42:14 ----------} bring maximum item count for one request with ZCL_CA_PARAMS


    "SGUTIER7 17:02:45 ----------{ create request and assign current item
    "-Current user profile determines initial request status, number range and initiator indicator(internal/external
    "-If request items reache maximum, a new request is created
    CHECK lt_keys IS NOT INITIAL.

    DATA:
      lt_csr_head TYPE STANDARD TABLE OF zdjs_csr_head,
      lt_csr_item TYPE STANDARD TABLE OF zdjs_csr_item.

    LOOP AT lt_keys ASSIGNING <ls_keys>.
      ASSIGN lt_plant_control[ werks = <ls_keys>-werks ] TO <ls_plant_control>.


      "SGUTIER7 09:53:45 ----------{ create a new header request if needed
      "Note: conditions to trigger new header request creation at the end of loop.
      IF <ls_plant_control>-csrequest-id IS INITIAL.

        DATA: lv_access_indicator TYPE zjs_de_csr_auth.

        IF <ls_plant_control>-is_admin = abap_true.
          lv_access_indicator = gc_adm.
        ELSEIF <ls_plant_control>-is_master_data_team = abap_true.
          lv_access_indicator = gc_mdt.
        ELSEIF <ls_plant_control>-is_external = abap_true.
          lv_access_indicator = gc_ext.
        ENDIF." <else> condition previously checked

        CALL METHOD initrequesth
          EXPORTING
            iv_werks            = <ls_plant_control>-werks
            iv_access_indicator = lv_access_indicator
          IMPORTING
            es_csr_head         = <ls_plant_control>-csrequest. "DATA(ls_head).
        INSERT <ls_plant_control>-csrequest INTO TABLE lt_csr_head.

      ENDIF."IF <ls_plant_control>-csrequest-id IS INITIAL.
      "SGUTIER7 09:53:45 ----------} create a new header request if needed



      "SGUTIER7 10:45:55 ----------{ add item to header
      CALL METHOD initrequesti
        EXPORTING
          iv_id       = <ls_plant_control>-csrequest-id
          iv_matnr    = <ls_keys>-matnr
          iv_mmsta    = lt_ongoing[ matnr = <ls_keys>-matnr werks = <ls_keys>-werks ]-mmsta
        IMPORTING
          es_csr_item = DATA(ls_head_item).

      ls_head_item-target_status = <ls_keys>-%param-target_status.
      INSERT ls_head_item INTO TABLE lt_csr_item.
      <ls_plant_control>-current_entries += 1.
      "SGUTIER7 10:45:55 ----------} add item to header




      "SGUTIER7 12:48:58 ----------{ Trigger new request creation based on max number of items reached
      IF <ls_plant_control>-current_entries = lv_top_entries.
        CLEAR <ls_plant_control>-csrequest.
      ENDIF.
      "SGUTIER7 12:48:58 ----------} Trigger new request creation based on max number of items reached



    ENDLOOP."LOOP AT lt_keys ASSIGNING <ls_keys>.
    "SGUTIER7 17:02:45 ----------} create request and assign current item


    "SGUTIER7 10:11:34 ----------{ Update to DB
    "1)Insert header entries
    INSERT zdjs_csr_head FROM TABLE @lt_csr_head.
    IF sy-subrc EQ 0."INSERT zplm_a_csr_head FROM TABLE lt_csr_head.

      LOOP AT lt_csr_head ASSIGNING FIELD-SYMBOL(<ls_csr_head>).
        lv_aux = |{ <ls_csr_head>-csrnr ALPHA = OUT }|.
        MESSAGE i204(zjs_msg_gap33) WITH lv_aux INTO lv_msg. "Request &1 was created.
        APPEND VALUE #(
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success text = lv_msg )
        ) TO reported-csr_cockpit2.
      ENDLOOP."LOOP AT lt_csr_head ASSIGNING FIELD-SYMBOL(<ls_csr_head>).

    ELSE."IF sy-subrc EQ 0."INSERT zplm_a_csr_head FROM TABLE lt_csr_head.

      MESSAGE i251(zjs_msg_gap33) INTO lv_msg. ""Program error: DB operation failed.
      APPEND VALUE #(
      %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
      ) TO reported-csr_cockpit2.

    ENDIF."IF sy-subrc EQ 0."INSERT zplm_a_csr_head FROM TABLE lt_csr_head.

    "2)Insert item entries
    INSERT zdjs_csr_item FROM TABLE @lt_csr_item.
    IF sy-subrc EQ 0."INSERT zplm_a_csr_item FROM TABLE lt_csr_item.

      LOOP AT lt_csr_item ASSIGNING FIELD-SYMBOL(<ls_csr_item>).

        lv_aux = |{ lt_csr_head[ id = <ls_csr_item>-csr_id ]-csrnr ALPHA = OUT }|.
        DATA(lv_aux2) = COND char18( WHEN strlen( <ls_csr_item>-matnr ) <= 15 THEN <ls_csr_item>-matnr
        ELSE <ls_csr_item>-matnr(15) && '...' ).
        MESSAGE i205(zjs_msg_gap33) WITH lv_aux2 lv_aux INTO lv_msg. "&1 was assigned to request &2.
        APPEND VALUE #(
        %key-matnr = <ls_csr_item>-matnr
        %key-werks = lt_csr_head[ id = <ls_csr_item>-csr_id ]-werks
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success text = lv_msg )
        ) TO reported-csr_cockpit2.

      ENDLOOP."LOOP AT lt_csr_item ASSIGNING FIELD-SYMBOL(<ls_csr_item>).

    ELSE."INSERT zplm_a_csr_item FROM TABLE lt_csr_item.

      MESSAGE i251(zjs_msg_gap33) INTO lv_msg. ""Program error: DB operation failed.
      APPEND VALUE #(
      %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
      ) TO reported-csr_cockpit2.

    ENDIF."INSERT zplm_a_csr_item FROM TABLE lt_csr_item.
    "SGUTIER7 10:11:34 ----------} Update to DB


    "SGUTIER7 12:37:30 ----------{ additional info message
    MESSAGE i206(zjs_msg_gap33) INTO lv_msg. "Choose "Go" to refresh the list.
    APPEND VALUE #(
    %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information text = lv_msg )
    ) TO reported-csr_cockpit2.
    "SGUTIER7 12:37:30 ----------} additional info message

  ENDMETHOD."METHOD generaterequest.

  "-----------------------------------------------------------------{ METHOD initadmin. }
  METHOD initadmin.

    es_admin-local_created_by = sy-uname.
    es_admin-local_last_changed_by = sy-uname.

    GET TIME STAMP FIELD es_admin-local_created_at.
    es_admin-local_last_changed_at = es_admin-local_created_at.
    es_admin-last_changed_at = es_admin-local_created_at.

  ENDMETHOD. "METHOD initadmin.

  "-----------------------------------------------------------------{ METHOD initrequesth. }
  METHOD initrequesth.

    CONSTANTS:
      lc_mode_ind_default TYPE c LENGTH 1 VALUE 'B', "Background
      lc_h_status_new     TYPE c LENGTH 2 VALUE 'H1', "New-Draft
      lc_h_status_open    TYPE c LENGTH 2 VALUE 'H2'. "Open


    CALL METHOD initadmin
      IMPORTING
        es_admin = DATA(ls_admin).

    TRY.

        MOVE-CORRESPONDING ls_admin TO es_csr_head.
        es_csr_head-id = cl_system_uuid=>create_uuid_x16_static( ).


        "SGUTIER7 17:01:44 ----------{ assign values for internal or external requestor
        CONSTANTS: lc_init_internal TYPE c LENGTH 1 VALUE 'I', "Initiated internally
                   lc_init_external TYPE c LENGTH 1 VALUE 'E', "Initiated externally
                   lc_range_draft   TYPE zjs_de_nrnr VALUE '02',
                   lc_range_open    TYPE zjs_de_nrnr VALUE '01',
                   lc_object        TYPE zjs_de_nrobj VALUE 'ZPLM_CSR'.
        DATA: lv_range_id TYPE zjs_de_nrnr.
        CASE iv_access_indicator.
          WHEN gc_mdt OR gc_adm. "Master Data Team: Full access
            es_csr_head-init_indicator = lc_init_internal. "internally initiated
            es_csr_head-csr_h_status = lc_h_status_open."Open Request
            lv_range_id = lc_range_open.
          WHEN gc_ext.
            es_csr_head-init_indicator = lc_init_external. "externally initiated
            es_csr_head-csr_h_status = lc_h_status_new. "New/Draft Request
            lv_range_id = lc_range_draft.
        ENDCASE."CASE gv_access_indicator.
        "SGUTIER7 17:01:44 ----------} assign values for internal or external requestor


        "SGUTIER7 17:07:24 ----------{ get request number based on range interval
        TRY.
            cl_numberrange_runtime=>number_get( EXPORTING nr_range_nr = lv_range_id
            object = lc_object "'ZPLM_CSR'
            IMPORTING number = DATA(lv_number)
            returncode = DATA(lv_rcode) ).
          CATCH cx_root.
            lv_rcode = 'E'.
        ENDTRY.
        IF lv_rcode IS INITIAL.
          es_csr_head-csrnr = lv_number+8.

        ENDIF.
        "SGUTIER7 17:07:24 ----------} get request number based on range interval


        es_csr_head-werks = iv_werks.
        es_csr_head-mode_indicator = lc_mode_ind_default.

      CATCH cx_root .
        CLEAR es_csr_head.
    ENDTRY.
  ENDMETHOD. "METHOD initrequesth.

  "-----------------------------------------------------------------{ METHOD initrequesti. }
  METHOD initrequesti.

    CONSTANTS: lc_i_status_initial TYPE c LENGTH 2 VALUE 'I1'. "Initial

    CALL METHOD initadmin
      IMPORTING
        es_admin = DATA(ls_admin).

    MOVE-CORRESPONDING ls_admin TO es_csr_item.

    es_csr_item-csr_id = iv_id.
    es_csr_item-matnr = iv_matnr.
    es_csr_item-current_status = iv_mmsta.
    es_csr_item-csr_i_status = lc_i_status_initial. "'I1'

  ENDMETHOD. "METHOD initrequesti.

  "-----------------------------------------------------------------{ METHOD createRequest. }
  "Dummy action: Frontend will present a button to call managed "Create" action of "CS Request (header)" entity
  METHOD createrequest.                                     "#EC NEEDED
    "Navigation implemented in frontend
  ENDMETHOD."METHOD createRequest.

  "-----------------------------------------------------------------{ METHOD SimulateChange. }
  METHOD simulatechange.

    "SGUTIER7 15:33:19 ----------{ obtain profile of current user for each plant
    TYPES:
      BEGIN OF lty_s_plant_control,
        werks               TYPE werks_d,
        is_master_data_team TYPE abap_bool,
        is_admin            TYPE abap_bool,
        is_external         TYPE abap_bool,
        csrequest           TYPE zdjs_csr_head,
        current_entries     TYPE int2,
      END OF lty_s_plant_control.
    DATA:
    lt_plant_control TYPE STANDARD TABLE OF lty_s_plant_control.

    lt_plant_control = CORRESPONDING #( keys ).
    SORT lt_plant_control BY werks.
    DELETE ADJACENT DUPLICATES FROM lt_plant_control COMPARING werks.

    LOOP AT lt_plant_control ASSIGNING FIELD-SYMBOL(<ls_plant_control>).

      "SGUTIER7 18:07:59 ----------{ determine if current user is MDT or external
      "current user=MDT? -> open
      "current user->EXT -> draft
      SELECT FROM zcjs_r_csr_auth_data( p_werks = @<ls_plant_control>-werks )
      FIELDS accessindicator, MAX( priority ) AS priority
      GROUP BY accessindicator
      INTO TABLE @DATA(lt_profiles).   "#EC CI_SEL_NESTED "#EC CI_SUBRC

      IF line_exists( lt_profiles[ accessindicator = gc_adm ] ).
        <ls_plant_control>-is_admin = abap_true.
      ELSE.
        <ls_plant_control>-is_admin = abap_false.
      ENDIF.

      IF line_exists( lt_profiles[ accessindicator = gc_mdt ] ).
        <ls_plant_control>-is_master_data_team = abap_true.
      ELSE.
        <ls_plant_control>-is_master_data_team = abap_false.
      ENDIF.

      IF line_exists( lt_profiles[ accessindicator = gc_ext ] ).
        <ls_plant_control>-is_external = abap_true.
      ELSE.
        <ls_plant_control>-is_external = abap_false.
      ENDIF.
      "SGUTIER7 18:07:59 ----------} determine if current user is MDT or external

    ENDLOOP."LOOP AT lt_keys_plants ASSIGNING FIELD-SYMBOL(<ls_keys_plants>).
    "SGUTIER7 15:33:19 ----------} obtain profile of current user for each plant

    "SGUTIER7 15:55:20 ----------{ send error message for non authorized entries
    DATA lt_keys LIKE keys.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_keys>).
      IF lt_plant_control[ werks = <ls_keys>-werks ]-is_admin = abap_true
      OR lt_plant_control[ werks = <ls_keys>-werks ]-is_master_data_team = abap_true
      OR lt_plant_control[ werks = <ls_keys>-werks ]-is_external = abap_true.
        APPEND <ls_keys> TO lt_keys.
      ELSE.
        MESSAGE i201(zjs_msg_gap33) WITH <ls_keys>-werks INTO DATA(lv_msg). "You are not authorized for plant &1
        APPEND VALUE #(
        %key = <ls_keys>-%key
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
        ) TO reported-csr_cockpit2.
      ENDIF.
    ENDLOOP."LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_keys>).
    "SGUTIER7 15:55:20 ----------} send error message for non authorized entries

    "SGUTIER7 16:11:50 ----------{ validate and exclude entries with ongoing changes/already taken
    "get potential ongoing changes to exclude ongoing changes from set
    CHECK lt_keys IS NOT INITIAL.

    "this is an unmanaged scenario and read is not implemented by default
    SELECT FROM zcjs_i_csr_cpit2
    FIELDS matnr, werks, csrnr, mmsta, csrhstatus
    FOR ALL ENTRIES IN @lt_keys
    WHERE matnr = @lt_keys-matnr
    AND werks = @lt_keys-werks
    INTO TABLE @DATA(lt_ongoing).      "#EC CI_SEL_NESTED "#EC CI_SUBRC

    "check item is not been already in process (ignore and issue warning message)
    CHECK lt_ongoing IS NOT INITIAL.
    LOOP AT lt_keys ASSIGNING <ls_keys>.

      DATA(lv_csrnr) = lt_ongoing[ matnr = <ls_keys>-matnr werks = <ls_keys>-werks ]-csrnr.
      DATA(lv_status) = lt_ongoing[ matnr = <ls_keys>-matnr werks = <ls_keys>-werks ]-csrhstatus.
      IF lv_csrnr IS NOT INITIAL
      AND lv_status NE gc_closed
      AND lv_status NE gc_cancelled
      AND lv_status NE gc_status_new.

        DATA(lv_aux) = |{ lv_csrnr ALPHA = OUT }|.
        MESSAGE i202(zjs_msg_gap33) WITH <ls_keys>-matnr lv_aux INTO lv_msg. "&1 already exists in request &2.
        APPEND VALUE #(
        %key = <ls_keys>-%key
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information text = lv_msg )
        ) TO reported-csr_cockpit2.

        DELETE lt_keys.

      ENDIF."IF lv_csrnr IS NOT INITIAL AND lv_status NE gc_closed AND NE gc_cancelled AND NE gc_status_new.

    ENDLOOP."LOOP AT lt_keys ASSIGNING <ls_keys>.
    "SGUTIER7 16:11:50 ----------} validate and exclude entries with ongoing changes/already taken



    "SGUTIER7 13:49:52 ----------{ check rules and generate log entries
    DATA lv_result TYPE boole_d.
    CONSTANTS: BEGIN OF c_suggest,
                 yes TYPE c LENGTH 1 VALUE 'Y',
                 no  TYPE c LENGTH 1 VALUE 'N',
               END OF c_suggest.
    DATA lt_simulation TYPE STANDARD TABLE OF zdjs_csr_sim.
    DATA lv_number_of_entries TYPE zjs_de_sytabix.
    LOOP AT lt_keys ASSIGNING <ls_keys>.

      APPEND INITIAL LINE TO lt_simulation ASSIGNING FIELD-SYMBOL(<ls_simulation>).
      <ls_simulation>-matnr = <ls_keys>-matnr.
      <ls_simulation>-werks = <ls_keys>-werks.
      <ls_simulation>-current_status = lt_ongoing[ matnr = <ls_keys>-matnr werks = <ls_keys>-werks ]-mmsta.
      <ls_simulation>-target_status = <ls_keys>-%param-target_status.
      CALL METHOD initadmin IMPORTING es_admin = DATA(ls_admin).
      MOVE-CORRESPONDING ls_admin TO <ls_simulation>.

      TRY.
          <ls_simulation>-simulation_id = cl_system_uuid=>create_uuid_x16_static( ).
        CATCH cx_root .
          <ls_simulation> = VALUE #( matnr = <ls_keys>-matnr werks = <ls_keys>-werks ).

          MESSAGE i254(zjs_msg_gap33) INTO lv_msg. "Program error: Internal ID could not be generated.
          APPEND VALUE #(
          %key = <ls_keys>-%key
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information text = lv_msg )
          ) TO reported-csr_cockpit2.
          CONTINUE.
      ENDTRY.

      CALL FUNCTION 'ZPLM_CSR_ASSESS_ITEM' DESTINATION 'NONE'
        EXPORTING
          iv_matnr          = <ls_simulation>-matnr
          iv_werks          = <ls_simulation>-werks
          iv_current_status = <ls_simulation>-current_status
          iv_target_status  = <ls_simulation>-target_status
          iv_csr_id         = <ls_simulation>-simulation_id
        IMPORTING
          ev_result         = lv_result.

      <ls_simulation>-sim_result = COND #( WHEN lv_result = abap_true THEN c_suggest-yes
      WHEN lv_result = abap_false THEN c_suggest-no
      ELSE lv_result ).

      <ls_simulation>-issues = <ls_simulation>-issues.


      lv_number_of_entries += 1.

    ENDLOOP."LOOP AT lt_keys ASSIGNING <ls_keys>.
    "SGUTIER7 13:49:52 ----------} check rules and generate log entries

    "SGUTIER7 00:38:50 ----------{ reduction: concatenation of multiple row values into one string
    "select only possible after method "assess_item", where log is filled

*    ""have to uncomment-----------------------------------------------------------------------------------------------------------------------------------
*    IF lt_simulation IS NOT INITIAL.
*        SELECT FROM zcjs_r_csr_issues_data2
*            FIELDS csrid, matnr, ruletype, iconid
*            FOR ALL ENTRIES IN @lt_simulation
*            WHERE csrid = @lt_simulation-simulation_id
*            AND matnr = @lt_simulation-matnr
*            INTO TABLE @DATA(lt_rule_types).
*    ENDIF."IF lt_simulation IS NOT INITIAL.
*
*    SORT lt_rule_types BY csrid matnr ruletype.
*    LOOP AT lt_simulation ASSIGNING <ls_simulation>.
*        LOOP AT lt_rule_types ASSIGNING FIELD-SYMBOL(<ls_rule_types>) WHERE csrid = <ls_simulation>-simulation_id AND matnr = <ls_simulation>-matnr.
*            IF <ls_simulation>-issues IS INITIAL.
*            <ls_simulation>-issues = <ls_rule_types>-iconid.
*            ELSE.
*            <ls_simulation>-issues = <ls_simulation>-issues && ',' && <ls_rule_types>-iconid.
*            ENDIF.
*        ENDLOOP."LOOP AT lt_rule_types ASSIGNING FIELD-SYMBOL(<ls_rule_types>) WHERE csrid = <ls_simulation>-simulation_id AND matnr = <ls_simulation>-matnr.
*    ENDLOOP."LOOP AT lt_simulation ASSIGNING <ls_simulation>.
*    "SGUTIER7 00:38:50 ----------} reduction: concatenation of multiple row values into one string
*    ""have to uncomment-----------------------------------------------------------------------------------------------------------------------------------





    "SGUTIER7 03:34:04 ----------{ save cockpit simulation entries
    MODIFY zdjs_csr_sim FROM TABLE @lt_simulation.
    IF sy-subrc IS NOT INITIAL.
      MESSAGE i251(zjs_msg_gap33) INTO lv_msg. ""Program error: DB operation failed.
      APPEND VALUE #(
      %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
      ) TO reported-csr_cockpit2.
    ENDIF."IF sy-subrc EQ 0."INSERT zdjs_csr_head FROM TABLE lt_csr_head.
    "SGUTIER7 03:34:04 ----------} save cockpit simulation entries





    "SGUTIER7 03:49:24 ----------{ display log generated message

    IF lv_number_of_entries IS NOT INITIAL.
      lv_aux = | { lv_number_of_entries }|.
      MESSAGE i255(zjs_msg_gap33) WITH lv_aux INTO lv_msg. "Simulation performed on &1 entries.
      APPEND VALUE #(
      %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success text = lv_msg )
      ) TO reported-csr_cockpit2.
    ENDIF."IF lv_number_of_entries IS NOT INITIAL.
    "SGUTIER7 03:49:24 ----------} display log generated message




  ENDMETHOD."METHOD SimulateChange.

  "-----------------------------------------------------------------{ METHOD MassChange. }
  METHOD masschange.

    "SGUTIER7 15:33:19 ----------{ obtain profile of current user for each plant
    TYPES:
      BEGIN OF lty_s_plant_control,
        werks               TYPE werks_d,
        is_master_data_team TYPE abap_bool,
        is_admin            TYPE abap_bool,
        is_external         TYPE abap_bool,
        csrequest           TYPE zdjs_csr_head,
        current_entries     TYPE int2,
      END OF lty_s_plant_control.
    DATA:
    lt_plant_control TYPE STANDARD TABLE OF lty_s_plant_control.

    lt_plant_control = CORRESPONDING #( keys ).
    SORT lt_plant_control BY werks.
    DELETE ADJACENT DUPLICATES FROM lt_plant_control COMPARING werks.

    LOOP AT lt_plant_control ASSIGNING FIELD-SYMBOL(<ls_plant_control>).

      "SGUTIER7 18:07:59 ----------{ determine if current user is MDT or external
      "current user=MDT? -> open
      "current user->EXT -> draft
      SELECT FROM zcjs_r_csr_auth_data( p_werks = @<ls_plant_control>-werks )
      FIELDS accessindicator, MAX( priority ) AS priority
      GROUP BY accessindicator
      INTO TABLE @DATA(lt_profiles).   "#EC CI_SEL_NESTED "#EC CI_SUBRC

      IF line_exists( lt_profiles[ accessindicator = gc_adm ] ).
        <ls_plant_control>-is_admin = abap_true.
      ELSE.
        <ls_plant_control>-is_admin = abap_false.
      ENDIF.

      IF line_exists( lt_profiles[ accessindicator = gc_mdt ] ).
        <ls_plant_control>-is_master_data_team = abap_true.
      ELSE.
        <ls_plant_control>-is_master_data_team = abap_false.
      ENDIF.

      IF line_exists( lt_profiles[ accessindicator = gc_ext ] ).
        <ls_plant_control>-is_external = abap_true.
      ELSE.
        <ls_plant_control>-is_external = abap_false.
      ENDIF.
      "SGUTIER7 18:07:59 ----------} determine if current user is MDT or external

    ENDLOOP."LOOP AT lt_keys_plants ASSIGNING FIELD-SYMBOL(<ls_keys_plants>).
    "SGUTIER7 15:33:19 ----------} obtain profile of current user for each plant



    "SGUTIER7 15:55:20 ----------{ send error message for non authorized entries
    DATA lt_keys LIKE keys.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_keys>).
      IF lt_plant_control[ werks = <ls_keys>-werks ]-is_admin = abap_true
      OR lt_plant_control[ werks = <ls_keys>-werks ]-is_master_data_team = abap_true.
        APPEND <ls_keys> TO lt_keys.
      ELSE.
        MESSAGE i201(zjs_msg_gap33) WITH <ls_keys>-werks INTO DATA(lv_msg). "You are not authorized for plant &1
        APPEND VALUE #(
        %key = <ls_keys>-%key
        " %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information text = lv_msg )
        ) TO reported-csr_cockpit2.
      ENDIF.
    ENDLOOP."LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_keys>).
    "SGUTIER7 15:55:20 ----------} send error message for non authorized entries



    "SGUTIER7 16:11:50 ----------{ validate and exclude entries with ongoing changes/already taken
    "get potential ongoing changes to exclude ongoing changes from set
    CHECK lt_keys IS NOT INITIAL.

    "this is an unmanaged scenario and read is not implemented by default
    SELECT FROM zcjs_i_csr_cpit2
    FIELDS matnr, werks, csrnr, mmsta, csrhstatus
    FOR ALL ENTRIES IN @lt_keys
    WHERE matnr = @lt_keys-matnr
    AND werks = @lt_keys-werks
    INTO TABLE @DATA(lt_ongoing).      "#EC CI_SEL_NESTED "#EC CI_SUBRC



    "check item is not been already in process (ignore and issue warning message)
    CHECK lt_ongoing IS NOT INITIAL.
    LOOP AT lt_keys ASSIGNING <ls_keys>.

      DATA(lv_csrnr) = lt_ongoing[ matnr = <ls_keys>-matnr werks = <ls_keys>-werks ]-csrnr.
      DATA(lv_status) = lt_ongoing[ matnr = <ls_keys>-matnr werks = <ls_keys>-werks ]-csrhstatus.
      IF lv_csrnr IS NOT INITIAL
      AND lv_status NE gc_closed
      AND lv_status NE gc_cancelled
      AND lv_status NE gc_status_new.

        DATA(lv_aux) = |{ lv_csrnr ALPHA = OUT }|.
        MESSAGE i202(zjs_msg_gap33) WITH <ls_keys>-matnr lv_aux INTO lv_msg. "&1 already exists in request &2.
        APPEND VALUE #(
        %key = <ls_keys>-%key
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information text = lv_msg )
        ) TO reported-csr_cockpit2.

        DELETE lt_keys.

      ENDIF."IF lv_csrnr IS NOT INITIAL AND lv_status NE gc_closed AND NE gc_cancelled AND NE gc_status_new.

    ENDLOOP."LOOP AT lt_keys ASSIGNING <ls_keys>.
    "SGUTIER7 16:11:50 ----------} validate and exclude entries with ongoing changes/already taken



    "SGUTIER7 13:49:52 ----------{ check rules and generate log entries
    DATA lv_result TYPE boole_d.
    CONSTANTS: BEGIN OF c_suggest,
                 yes TYPE c LENGTH 1 VALUE 'Y',
                 no  TYPE c LENGTH 1 VALUE 'N',
               END OF c_suggest.
    DATA lt_process_result TYPE STANDARD TABLE OF zdjs_csr_sim.
    DATA lv_number_of_entries TYPE zjs_de_sytabix.
    LOOP AT lt_keys ASSIGNING <ls_keys>.

      APPEND INITIAL LINE TO lt_process_result ASSIGNING FIELD-SYMBOL(<ls_process_result>).
      <ls_process_result>-matnr = <ls_keys>-matnr.
      <ls_process_result>-werks = <ls_keys>-werks.
      <ls_process_result>-current_status = lt_ongoing[ matnr = <ls_keys>-matnr werks = <ls_keys>-werks ]-mmsta.
      <ls_process_result>-target_status = <ls_keys>-%param-target_status.
      CALL METHOD initadmin IMPORTING es_admin = DATA(ls_admin).
      MOVE-CORRESPONDING ls_admin TO <ls_process_result>.

      TRY.
          <ls_process_result>-simulation_id = cl_system_uuid=>create_uuid_x16_static( ).
        CATCH cx_root .
          <ls_process_result> = VALUE #( matnr = <ls_keys>-matnr werks = <ls_keys>-werks ).

          MESSAGE i254(zjs_msg_gap33) INTO lv_msg. "Program error: Internal ID could not be generated.
          APPEND VALUE #(
          %key = <ls_keys>-%key
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information text = lv_msg )
          ) TO reported-csr_cockpit2.
          CONTINUE.
      ENDTRY.

      CALL FUNCTION 'ZPLM_CSR_PROCESS_ITEM' DESTINATION 'NONE'
        EXPORTING
          iv_matnr          = <ls_process_result>-matnr
          iv_werks          = <ls_process_result>-werks
          iv_current_status = <ls_process_result>-current_status
          iv_target_status  = <ls_process_result>-target_status
          iv_csr_id         = <ls_process_result>-simulation_id
        IMPORTING
          ev_result         = lv_result.

      <ls_process_result>-sim_result = COND #( WHEN lv_result = abap_true THEN c_suggest-yes
      WHEN lv_result = abap_false THEN c_suggest-no
      ELSE lv_result ).





      <ls_process_result>-issues = <ls_process_result>-issues.


      lv_number_of_entries += 1.

    ENDLOOP."LOOP AT lt_keys ASSIGNING <ls_keys>.
    "SGUTIER7 13:49:52 ----------} check rules and generate log entries



    "SGUTIER7 00:38:50 ----------{ reduction: concatenation of multiple row values into one string
    "select only possible after method "assess_item", where log is filled

*        "have to uncomment from this line-----------------------------------------------------------------------------------------------------------------
*    IF lt_process_result IS NOT INITIAL.
*        SELECT FROM zplm_r_csr_issues_data2
*            FIELDS csrid, matnr, ruletype, iconid
*            FOR ALL ENTRIES IN @lt_process_result
*            WHERE csrid = @lt_process_result-simulation_id
*            AND matnr = @lt_process_result-matnr
*            INTO TABLE @DATA(lt_rule_types).
*    ENDIF."IF lt_simulation IS NOT INITIAL.
*
*    SORT lt_rule_types BY csrid matnr ruletype.
*    LOOP AT lt_process_result ASSIGNING <ls_process_result>.
*        LOOP AT lt_rule_types ASSIGNING FIELD-SYMBOL(<ls_rule_types>) WHERE csrid = <ls_process_result>-simulation_id AND matnr = <ls_process_result>-matnr.
*            IF <ls_process_result>-issues IS INITIAL.
*                <ls_process_result>-issues = <ls_rule_types>-iconid.
*            ELSE.
*                <ls_process_result>-issues = <ls_process_result>-issues && ',' && <ls_rule_types>-iconid.
*            ENDIF.
*        ENDLOOP."LOOP AT lt_rule_types ASSIGNING FIELD-SYMBOL(<ls_rule_types>) WHERE csrid = <ls_process_result>-simulation_id AND matnr = <ls_process_result>-matnr.
*    ENDLOOP."LOOP AT lt_simulation ASSIGNING <ls_process_result>.
*    "SGUTIER7 00:38:50 ----------} reduction: concatenation of multiple row values into one string
*        "have to uncomment from this line-----------------------------------------------------------------------------------------------------------------





    "SGUTIER7 03:34:04 ----------{ save cockpit simulation entries
    MODIFY zdjs_csr_sim FROM TABLE @lt_process_result.
    IF sy-subrc IS NOT INITIAL.
      MESSAGE i251(zjs_msg_gap33) INTO lv_msg. ""Program error: DB operation failed.
      APPEND VALUE #(
      %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information text = lv_msg )
      ) TO reported-csr_cockpit2.
    ENDIF."IF sy-subrc EQ 0."INSERT zdjs_csr_head FROM TABLE lt_csr_head.
    "SGUTIER7 03:34:04 ----------} save cockpit simulation entries





    "SGUTIER7 03:49:24 ----------{ display log generated message

    IF lv_number_of_entries IS NOT INITIAL.
      lv_aux = | { lv_number_of_entries }|.
      MESSAGE i272(zjs_msg_gap33) WITH lv_aux INTO lv_msg. "Mass Change performed on &1 entries.
      APPEND VALUE #(
      %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success text = lv_msg )
      ) TO reported-csr_cockpit2.
    ENDIF."IF lv_number_of_entries IS NOT INITIAL.
    "SGUTIER7 03:49:24 ----------} display log generated message


  ENDMETHOD."METHOD MassChange.

  "-----------------------------------------------------------------{ METHOD ClearResults. }
  METHOD clearresults.

    IF keys IS NOT INITIAL.

      "SGUTIER7 16:11:26 ----------{ prepare ranges to replace previous FOR ALL ENTRIES (not allowed)
      DATA: lt_matnr_range TYPE RANGE OF matnr,
            lt_werks_range TYPE RANGE OF werks_d.

      lt_matnr_range = VALUE #( FOR <ls_keys_for> IN keys ( sign = 'I'
                                                            option = 'EQ'
                                                            low = <ls_keys_for>-matnr
                                                            high = '' ) ).

      lt_werks_range = VALUE #( FOR <ls_keys_for2> IN keys ( sign = 'I'
                                                             option = 'EQ'
                                                             low = <ls_keys_for2>-werks
                                                             high = '' ) ).
      "SGUTIER7 16:11:26 ----------} prepare ranges to replace previous FOR ALL ENTRIES (not allowed)

      "SGUTIER7 15:52:30 ----------{ get pre-selection
      SELECT FROM zcjs_i_csr_cpit2
          FIELDS matnr, werks, ongoing_change , csrnr , \_headerrequest\_csrhstatus_text-csr_h_status_text AS csr_h_status_text ", mmsta, csrhstatus
          WHERE matnr IN @lt_matnr_range
          AND werks IN @lt_werks_range
          INTO TABLE @DATA(lt_pre_selection). "#EC CI_SEL_NESTED "#EC CI_SUBRC
      "SGUTIER7 15:52:30 ----------} get pre-selection


      IF lt_pre_selection IS NOT INITIAL.


        "SGUTIER7 15:52:46 ----------{ report entries with an ongoing change request
        DATA lt_selection LIKE lt_pre_selection.

        LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_keys>).

          IF lt_pre_selection[ matnr = <ls_keys>-matnr werks = <ls_keys>-werks ]-ongoing_change = abap_true.
            MESSAGE i299(zjs_msg_gap33)
            WITH |{ <ls_keys>-matnr ALPHA = OUT }|
            |{ <ls_keys>-werks ALPHA = OUT }|
            |{ lt_pre_selection[ matnr = <ls_keys>-matnr werks = <ls_keys>-werks ]-csrnr ALPHA = OUT }|
            |{ lt_pre_selection[ matnr = <ls_keys>-matnr werks = <ls_keys>-werks ]-csr_h_status_text }|
            INTO DATA(lv_msg). "Part &1 in plant &2 is in request &3 with status &4.
            APPEND VALUE #(
            %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information text = lv_msg )
            ) TO reported-csr_cockpit2.
          ELSE."IF lt_pre_selection[ matnr = <ls_keys>-matnr werks = <ls_keys>-werks ]-ongoing_change = abap_true.
            APPEND lt_pre_selection[ matnr = <ls_keys>-matnr werks = <ls_keys>-werks ] TO lt_selection .
          ENDIF."IF lt_pre_selection[ matnr = <ls_keys>-matnr werks = <ls_keys>-werks ]-ongoing_change = abap_true.

        ENDLOOP."LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_keys>).
        "SGUTIER7 15:52:46 ----------} report entries with an ongoing change request

        IF lt_selection IS NOT INITIAL.

          "SGUTIER7 16:29:18 ----------{ get simulations and results for individual materials
          SELECT FROM zcjs_i_csr_sim
          FIELDS matnr, werks, simulationid
          FOR ALL ENTRIES IN @lt_selection
          WHERE matnr = @lt_selection-matnr
          AND werks = @lt_selection-werks
          INTO TABLE @DATA(lt_simulation_result).
          "SGUTIER7 16:29:18 ----------} get simulations and results for individual materials

          IF lt_simulation_result IS NOT INITIAL.

            DATA: lt_uuid_range TYPE RANGE OF sysuuid_x16.

            lt_uuid_range = VALUE #( FOR <ls_simulation_result_for> IN lt_simulation_result (
            sign = 'I'
            option = 'EQ'
            low = <ls_simulation_result_for>-simulationid
            "high = ''
            ) ).



            DATA lt_zplm_a_csr_sim TYPE STANDARD TABLE OF zdjs_csr_sim.

            lt_zplm_a_csr_sim = VALUE #( FOR <ls_simulation_result_for2> IN lt_simulation_result (
            matnr = <ls_simulation_result_for2>-matnr
            werks = <ls_simulation_result_for2>-werks
            ) ).


            DATA(lv_delete_counter) = lines( lt_simulation_result ).

            IF lt_zplm_a_csr_sim IS NOT INITIAL.
              DELETE zdjs_csr_sim FROM TABLE @lt_zplm_a_csr_sim.
            ENDIF."IF lt_zplm_a_csr_sim IS NOT INITIAL.

            IF lt_uuid_range IS NOT INITIAL.
              DELETE FROM zdjs_csr_log WHERE csr_id IN @lt_uuid_range.
            ENDIF."IF lt_uuid_range IS NOT INITIAL.

          ENDIF."IF lt_simulation_result IS NOT INITIAL.

        ENDIF."IF lt_selection IS NOT INITIAL.

      ENDIF."IF lt_pre_selection IS NOT INITIAL.

    ENDIF."IF keys IS NOT INITIAL.

    "SGUTIER7 03:49:24 ----------{ display log generated message

    IF lv_delete_counter IS NOT INITIAL.
      DATA(lv_aux) = | { lv_delete_counter }|.
      MESSAGE i401(zjs_msg_gap33) WITH lv_aux INTO lv_msg. "&1 entries cleared.
      APPEND VALUE #(
      %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success text = lv_msg )
      ) TO reported-csr_cockpit2.
    ENDIF."IF lv_delete_counter IS NOT INITIAL.
    "SGUTIER7 03:49:24 ----------} display log generated message

    "SGUTIER7 16:20:01 ----------{ set action result
    DATA lt_keys_for_update TYPE TABLE FOR READ RESULT zcjs_i_csr_cpit2.

    LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_keys_result>).

      APPEND INITIAL LINE TO lt_keys_for_update ASSIGNING FIELD-SYMBOL(<ls_keys_for_update>).
      MOVE-CORRESPONDING <ls_keys_result> TO <ls_keys_for_update>.

    ENDLOOP."LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_keys_result>).

    result = VALUE #( FOR ls_keys_for_update IN lt_keys_for_update ( %tky = ls_keys_for_update-%tky
    %param = ls_keys_for_update ) ).
    "SGUTIER7 16:20:01 ----------} set action result

  ENDMETHOD."METHOD ClearResults.

ENDCLASS.

CLASS lsc_ZCJS_I_CSR_CPIT2 DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_ZCJS_I_CSR_CPIT2 IMPLEMENTATION.

  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.
  ENDMETHOD.

  METHOD cleanup.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
