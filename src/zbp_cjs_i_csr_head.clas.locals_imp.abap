CLASS lhc_CSRequest DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    CONSTANTS:
      gc_csr_h_status_new       TYPE c LENGTH 2 VALUE 'H1',
      gc_csr_h_status_open      TYPE c LENGTH 2 VALUE 'H2',
      gc_csr_h_status_assig     TYPE c LENGTH 2 VALUE 'H3',
      gc_csr_h_status_hold_po   TYPE c LENGTH 2 VALUE 'H4',
      gc_csr_h_status_closed    TYPE c LENGTH 2 VALUE 'H6',
      gc_csr_h_status_cancelled TYPE c LENGTH 2 VALUE 'H7',
      gc_csr_h_status_onhold    TYPE c LENGTH 2 VALUE 'H8',
      gc_master_data_team       TYPE c LENGTH 3 VALUE 'MDT',
      gc_external_user          TYPE c LENGTH 3 VALUE 'EXT',
      gc_purchasing_team        TYPE c LENGTH 3 VALUE 'PUR',
      gc_support_admin          TYPE c LENGTH 3 VALUE 'ADM',
      BEGIN OF gc_mode,
        online     TYPE c LENGTH 1 VALUE 'O',
        background TYPE c LENGTH 1 VALUE 'B',
      END OF gc_mode,
      BEGIN OF gc_csr_i_status,
        approved   TYPE c LENGTH 2 VALUE 'U1',
        retry      TYPE c LENGTH 2 VALUE 'U2',
        updated    TYPE c LENGTH 2 VALUE 'I3',
        error      TYPE c LENGTH 2 VALUE 'I4',
        open       TYPE c LENGTH 2 VALUE 'I1', "this is the initial status
        open_u     TYPE c LENGTH 2 VALUE 'U4', "this is assigned by the user
        in_process TYPE c LENGTH 2 VALUE 'I2', "this is assigned by the job while processing the item (to block the entry)
      END OF gc_csr_i_status.

    TYPES: BEGIN OF gty_s_features,
             submit             TYPE if_abap_behv=>t_xflag,
             checkrules         TYPE if_abap_behv=>t_xflag,
             assign             TYPE if_abap_behv=>t_xflag,
             setonhold          TYPE if_abap_behv=>t_xflag,
             setopen            TYPE if_abap_behv=>t_xflag,
             " process TYPE if_abap_behv=>t_xflag,
             applychanges       TYPE if_abap_behv=>t_xflag,
             hold_po            TYPE if_abap_behv=>t_xflag,
             cancel             TYPE if_abap_behv=>t_xflag,
             delete             TYPE if_abap_behv=>t_xflag,
             edit               TYPE if_abap_behv=>t_xflag,
             edit_csrhstatus    TYPE if_abap_behv=>t_xflag,
             edit_initindicator TYPE if_abap_behv=>t_xflag,
             edit_modeindicator TYPE if_abap_behv=>t_xflag,
             edit_assignee      TYPE if_abap_behv=>t_xflag,
           END OF gty_s_features.


    METHODS:
      get_instance_authorizations FOR INSTANCE AUTHORIZATION
        IMPORTING keys REQUEST requested_authorizations FOR csrequest RESULT result,
      get_instance_features FOR INSTANCE FEATURES IMPORTING keys
        REQUEST requested_features FOR csrequest RESULT result,
      get_global_features FOR GLOBAL FEATURES
        IMPORTING REQUEST requested_features FOR csrequest RESULT result,
      assigncsrnumber FOR DETERMINE ON SAVE
        IMPORTING keys FOR csrequest~assigncsrnumber.


    METHODS:
      submitrequest FOR MODIFY
        IMPORTING keys FOR ACTION csrequest~submitrequest RESULT result,
      checkrules FOR MODIFY
        IMPORTING keys FOR ACTION csrequest~checkrules RESULT result,
      assignrequest FOR MODIFY
        IMPORTING keys FOR ACTION csrequest~assignrequest RESULT result,
      setonhold FOR MODIFY
        IMPORTING keys FOR ACTION csrequest~setonhold RESULT result,
      setopen FOR MODIFY
        IMPORTING keys FOR ACTION csrequest~setopen RESULT result,
      " processrequest FOR MODIFY
      " IMPORTING keys FOR ACTION csrequest~processrequest RESULT result,
      holdporequest FOR MODIFY
        IMPORTING keys FOR ACTION csrequest~holdporequest RESULT result,
      cancelrequest FOR MODIFY
        IMPORTING keys FOR ACTION csrequest~cancelrequest RESULT result,
      deletenotifications FOR DETERMINE ON SAVE
        IMPORTING keys FOR csrequest~deletenotifications,
      precheck_cba_item FOR PRECHECK
        IMPORTING entities FOR CREATE csrequest\_item,
      " changestatustoopen FOR DETERMINE ON SAVE
      " IMPORTING keys FOR csrequest~changestatustoopen,
      precheck_create FOR PRECHECK
        IMPORTING entities FOR CREATE csrequest,
      applychanges FOR MODIFY
        IMPORTING keys FOR ACTION csrequest~applychanges RESULT result.


    METHODS:
      det_instance_features
        IMPORTING is_csrequest_fields TYPE zcjs_i_csr_head
        RETURNING VALUE(rs_features)  TYPE gty_s_features.


ENDCLASS.

CLASS lhc_CSRequest IMPLEMENTATION.

  METHOD cancelRequest.


    DATA lt_csr_for_update TYPE TABLE FOR UPDATE zcjs_i_csr_head.
    DATA(lt_keys_to_switch) = keys.

    " read relevant CSR instance data (only CSR status)
    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    FIELDS ( csrhstatus )
    WITH CORRESPONDING #( lt_keys_to_switch )
    RESULT DATA(lt_csrequests).

    LOOP AT lt_csrequests ASSIGNING FIELD-SYMBOL(<ls_csrequest>).
      APPEND VALUE #( %tky = <ls_csrequest>-%tky
      csrhstatus = gc_csr_h_status_cancelled
      ) TO lt_csr_for_update.
    ENDLOOP.

    " update data with Cancelled status
    MODIFY ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    UPDATE FIELDS ( csrhstatus )
    WITH lt_csr_for_update.

    " read changed data for action result
    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    ALL FIELDS WITH
    CORRESPONDING #( lt_csrequests )
    RESULT DATA(lt_csrequests_cancelled).

    " set action result
    result = VALUE #( FOR ls_csrequest IN lt_csrequests_cancelled ( %tky = ls_csrequest-%tky
   %param = ls_csrequest ) ).

  ENDMETHOD.

  METHOD submitRequest.

    "SGUTIER7 21:38:47 ----------{ read relevant CSR instance data
    "(only CSR status + number + plant + materials)
    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest FIELDS ( id csrhstatus csrnr werks ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_requests)
    ENTITY csrequest BY \_item FIELDS ( csrid matnr ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_items).
    "SGUTIER7 21:38:47 ----------} read relevant CSR instance data


    "SGUTIER7 01:35:31 ----------{ set default result
    "1)read changed data for action result
    "2)set action result
    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    ALL FIELDS WITH
    CORRESPONDING #( lt_requests )
    RESULT DATA(lt_csrequests_default).

    result = VALUE #( FOR <ls_req_default> IN lt_csrequests_default ( %tky = <ls_req_default>-%tky
    %param = <ls_req_default> ) ).
    "SGUTIER7 01:35:31 ----------} set default result


    "SGUTIER7 21:52:16 ----------{ prepare "for all entries" input table
    TYPES: BEGIN OF ty_s_foe_item,
             matnr TYPE matnr,
             werks TYPE werks_d,
           END OF ty_s_foe_item.
    DATA: lt_foe_items TYPE STANDARD TABLE OF ty_s_foe_item.

    lt_foe_items = VALUE #( FOR <ls_item_for> IN lt_items (
    matnr = <ls_item_for>-matnr
    werks = lt_requests[ KEY entity id = <ls_item_for>-csrid ]-werks
    ) ).
    CHECK lt_foe_items IS NOT INITIAL.
    "SGUTIER7 21:52:16 ----------} prepare "for all entries" input table


    "SGUTIER7 21:39:50 ----------{ get ongoing status for materials
    TYPES: BEGIN OF ty_s_items_ongoing_change,
             matnr          TYPE matnr,
             werks          TYPE werks_d,
             ongoing_change TYPE boole_d,
             id             TYPE sysuuid_x16,
             csrnr          TYPE c LENGTH 12,
           END OF ty_s_items_ongoing_change.
    DATA: ls_items_ongoing_change TYPE ty_s_items_ongoing_change,
          lt_items_ongoing_change TYPE STANDARD TABLE OF ty_s_items_ongoing_change.
    SELECT FROM zcjs_i_csr_cpit2
    FIELDS matnr, werks, ongoing_change, id, csrnr
    FOR ALL ENTRIES IN @lt_foe_items
    WHERE matnr = @lt_foe_items-matnr
    AND werks = @lt_foe_items-werks
    INTO TABLE @lt_items_ongoing_change. "#EC CI_SEL_NESTED "#EC CI_SUBRC
    "SGUTIER7 21:39:50 ----------} get ongoing status for materials


    "SGUTIER7 22:10:59 ----------{ check items already taken / with an ongoing process
    "check current request doesn't have items with ongoing changes, otherwise issue
    "an error message "Item X is already included in request Y"
    "check item is not been already in process (ignore and issue message)
    "1)return message for each item already taken
    "2)header request with items already taken are deleted from internal table
    SORT: lt_requests BY id,
    lt_items BY csrid.
    LOOP AT lt_requests ASSIGNING FIELD-SYMBOL(<ls_request>).

      DATA: lv_bad_request TYPE boole_d.
      lv_bad_request = abap_false.
      LOOP AT lt_items ASSIGNING FIELD-SYMBOL(<ls_item>) WHERE csrid = <ls_request>-id.

        CLEAR ls_items_ongoing_change.
        ls_items_ongoing_change = VALUE #( lt_items_ongoing_change[ matnr = <ls_item>-matnr
        werks = <ls_request>-werks ] OPTIONAL ).
        IF ls_items_ongoing_change-ongoing_change = abap_true.

          DATA(lv_aux) = |{ ls_items_ongoing_change-csrnr ALPHA = OUT }|.
          MESSAGE i202(zjs_msg_gap33) WITH ls_items_ongoing_change-matnr lv_aux INTO DATA(lv_msg). "&1 already exists in request &2.

          APPEND VALUE #(
          %key = <ls_request>-%key
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
          ) TO reported-csrequest.

          lv_bad_request = abap_true.

        ENDIF."IF ls_items_ongoing_change IS INITIAL.

      ENDLOOP."LOOP AT lt_items ASSIGNING FIELD-SYMBOL(<ls_item>) WHERE csrid = <ls_request>-id.

      IF lv_bad_request = abap_true.
        DELETE lt_requests.
      ENDIF.

    ENDLOOP."LOOP AT lt_requests ASSIGNING FIELD-SYMBOL(<ls_request>).

    CHECK lt_requests IS NOT INITIAL.
    "SGUTIER7 22:10:59 ----------} check items already taken / with an ongoing process


    "SGUTIER7 00:45:29 ----------{ requests with no MDT recipients are discarded
    SELECT FROM zcjs_r_csr_email_data
    FIELDS DISTINCT werks, useremail
    FOR ALL ENTRIES IN @lt_requests
    WHERE werks = @lt_requests-werks
    AND userprofile = @gc_master_data_team
    INTO TABLE @DATA(lt_recipients_by_plant). "#EC CI_SEL_NESTED "#EC CI_SUBRC

    LOOP AT lt_requests ASSIGNING <ls_request>.

      IF NOT line_exists( lt_recipients_by_plant[ werks = <ls_request>-werks ] ).

        MESSAGE i225(zjs_msg_gap33) WITH <ls_request>-werks INTO lv_msg. "No MDT recipients found for plant &1.
        APPEND VALUE #(
        %key = <ls_request>-%key
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
        ) TO reported-csrequest.

        DELETE lt_requests.

      ENDIF."IF NOT line_exists( lt_recipients_by_plant[ werks = <ls_request>-werks ] ).

    ENDLOOP."LOOP AT lt_requests ASSIGNING <ls_request>.

    CHECK lt_requests IS NOT INITIAL.
    "SGUTIER7 00:45:29 ----------} requests with no MDT recipients are discarded


    "SGUTIER7 00:28:55 ----------{ prepare new number for open requests from range interval
    "include the generation and replacement of a request number, since it comes with a number from a draft range
    "requests with no generated number are discarded
    LOOP AT lt_requests ASSIGNING <ls_request>.

      CONSTANTS: lc_nr_range_nr TYPE zjs_de_nrnr VALUE '01',
                 lc_object      TYPE zjs_de_nrobj VALUE 'ZPLM_CSR'.
      TRY.
          cl_numberrange_runtime=>number_get( EXPORTING nr_range_nr = lc_nr_range_nr "'01'
          object = lc_object "'ZPLM_CSR'
          IMPORTING number = DATA(lv_number)
          returncode = DATA(lv_rcode) ).
        CATCH cx_root .
          lv_rcode = 'E'.
      ENDTRY.
      IF lv_rcode IS INITIAL. "cl_numberrange_runtime=>number_get

        <ls_request>-csrnr = lv_number+8.

      ELSE."IF lv_rcode IS INITIAL. "cl_numberrange_runtime=>number_get

        CLEAR lv_rcode.

        MESSAGE i252(zjs_msg_gap33) INTO lv_msg. "Program error: Request Number could not be assigned.
        APPEND VALUE #(
        %key = <ls_request>-%key
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
        ) TO reported-csrequest.

        DELETE lt_requests.

      ENDIF."IF lv_rcode IS INITIAL. "cl_numberrange_runtime=>number_get

    ENDLOOP."LOOP AT lt_requests ASSIGNING <ls_request>.

    CHECK lt_requests IS NOT INITIAL.
    "SGUTIER7 00:28:55 ----------} prepare new number for open requests from range interval


    "SGUTIER7 01:06:35 ----------{ update request number and status
    "update data with Open status and Open request number
    DATA lt_csr_for_update TYPE TABLE FOR UPDATE zcjs_i_csr_head.

    lt_csr_for_update = VALUE #( FOR <ls_reqs_for> IN lt_requests (
    %tky = <ls_reqs_for>-%tky
    csrnr = <ls_reqs_for>-csrnr
    csrhstatus = gc_csr_h_status_open
    ) ).
    MODIFY ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    UPDATE FIELDS ( csrnr csrhstatus )
    WITH lt_csr_for_update.
    "SGUTIER7 01:06:35 ----------} update request number and status


    "SGUTIER7 01:18:08 ----------{ send notification
    "make sure update comes first and then notification

    CONSTANTS:
      lc_mdt_notification       TYPE c LENGTH 1 VALUE 'M',
      lc_notification_generated TYPE c LENGTH 1 VALUE 'G',
      lc_recipient_to           TYPE c LENGTH 1 VALUE '1'.
    DATA ls_notif TYPE zdjs_csr_notif.
    DATA lt_notif_recipients TYPE STANDARD TABLE OF zdjs_csr_not_i.

    GET TIME STAMP FIELD DATA(lv_timestamp).
    SORT lt_requests BY werks.
    LOOP AT lt_requests ASSIGNING <ls_request>.
      ls_notif-id = <ls_request>-id.
      ls_notif-notiftype = lc_mdt_notification.
      ls_notif-status = lc_notification_generated.
      ls_notif-local_created_by = sy-uname.
      ls_notif-local_created_at = lv_timestamp.
      ls_notif-local_last_changed_by = sy-uname.
      ls_notif-local_last_changed_at = lv_timestamp.
      ls_notif-last_changed_at = lv_timestamp.

      lt_notif_recipients = VALUE #( FOR <ls_rec_x_plant>
      IN lt_recipients_by_plant
      INDEX INTO lv_index
      WHERE ( werks = <ls_request>-werks )
      ( id = <ls_request>-id
      notiftype = lc_mdt_notification
      recipienttype = lc_recipient_to
      log_item = CONV zjs_de_item( lv_index )
      recipientaddr = <ls_rec_x_plant>-useremail
      local_created_by = sy-uname
      local_created_at = lv_timestamp
      local_last_changed_by = sy-uname
      local_last_changed_at = lv_timestamp
      last_changed_at = lv_timestamp
      )
      ).
      DELETE FROM zdjs_csr_not_i WHERE id = @<ls_request>-id AND notiftype = @lc_mdt_notification.
      DELETE FROM zdjs_csr_notif WHERE id = @<ls_request>-id AND notiftype = @lc_mdt_notification.
      INSERT zdjs_csr_notif FROM @ls_notif.
      INSERT zdjs_csr_not_i FROM TABLE @lt_notif_recipients.

      lv_aux = |{ <ls_request>-csrnr ALPHA = OUT }|.
      MESSAGE i268(zjs_msg_gap33) WITH lv_aux INTO lv_msg. "A notification was generated to MDT for req. &1.
      APPEND VALUE #(
      %key = <ls_request>-%key
      %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success text = lv_msg )
      ) TO reported-csrequest.

    ENDLOOP."LOOP AT lt_requests ASSIGNING <ls_request>.

    "SGUTIER7 01:18:08 ----------} send notification


    "SGUTIER7 01:35:31 ----------{ set result
    "1)read changed data for action result
    "2)set action result
    "3) message
    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    ALL FIELDS WITH
    CORRESPONDING #( lt_requests )
    RESULT DATA(lt_csrequests_submitted).

    result = VALUE #( FOR ls_csrequest IN lt_csrequests_submitted ( %tky = ls_csrequest-%tky
    %param = ls_csrequest ) ).
    MESSAGE i271(zjs_msg_gap33) INTO lv_msg. "Please go back to list page.
    APPEND VALUE #(
    %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information text = lv_msg )
    ) TO reported-csrequest.

    "SGUTIER7 01:35:31 ----------} set result

  ENDMETHOD.

  METHOD assignrequest.

    DATA lt_csr_for_update TYPE TABLE FOR UPDATE zcjs_i_csr_head.
    DATA(lt_keys_to_update) = keys.


    " read relevant CSR instance data (only CSR status & assignee)
    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    FIELDS ( csrhstatus assignee werks csrnr id )
    WITH CORRESPONDING #( lt_keys_to_update )
    RESULT DATA(lt_csrequests).

    LOOP AT lt_csrequests ASSIGNING FIELD-SYMBOL(<ls_csrequest>).

      IF <ls_csrequest>-assignee IS NOT INITIAL.

        DATA lt_recip_cc TYPE zjs_tt_gpp_html_lines.
        SELECT DISTINCT useremail FROM zcjs_r_csr_email_data
        WHERE werks = @<ls_csrequest>-werks
        AND userid = @<ls_csrequest>-assignee
        INTO TABLE @lt_recip_cc.       "#EC CI_SEL_NESTED "#EC CI_SUBRC

      ENDIF."IF <ls_csrequest>-assignee IS NOT INITIAL.


      DATA(lv_assignee) = lt_keys_to_update[ KEY draft %tky = <ls_csrequest>-%tky ]-%param-assignee.

      DATA lt_recipients TYPE zjs_tt_gpp_html_lines.
      SELECT DISTINCT useremail FROM zcjs_r_csr_email_data
      WHERE werks = @<ls_csrequest>-werks
      AND userid = @lv_assignee
      INTO TABLE @lt_recipients.       "#EC CI_SEL_NESTED "#EC CI_SUBRC

      IF lines( lt_recipients ) = 0.

        MESSAGE i227(zjs_msg_gap33) WITH <ls_csrequest>-werks INTO DATA(lv_msg). "E-mail address for user &1 not found.
        APPEND VALUE #(
        %key-id = <ls_csrequest>-%key-id
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
        ) TO reported-csrequest.
        CONTINUE.
      ELSE.
        APPEND VALUE #( %tky = <ls_csrequest>-%tky
        csrhstatus = gc_csr_h_status_assig
        assignee = lv_assignee
        ) TO lt_csr_for_update.
      ENDIF.



      "SGUTIER7 01:18:08 ----------{ send notification
      "make sure update comes first and then notification

      CONSTANTS:
        lc_asg_notification       TYPE c LENGTH 1 VALUE 'A',
        lc_notification_generated TYPE c LENGTH 1 VALUE 'G',
        lc_recipient_to           TYPE c LENGTH 1 VALUE '1',
        lc_recipient_cc           TYPE c LENGTH 1 VALUE '2'.
      DATA ls_notif TYPE zdjs_csr_notif.
      DATA lt_notif_recipients TYPE STANDARD TABLE OF zdjs_csr_not_i.
      DATA lt_notif_recipients_aux TYPE STANDARD TABLE OF zdjs_csr_not_i.

      GET TIME STAMP FIELD DATA(lv_timestamp).
      ls_notif-id = <ls_csrequest>-id.
      ls_notif-notiftype = lc_asg_notification.
      ls_notif-status = lc_notification_generated.
      ls_notif-local_created_by = sy-uname.
      ls_notif-local_created_at = lv_timestamp.
      ls_notif-local_last_changed_by = sy-uname.
      ls_notif-local_last_changed_at = lv_timestamp.
      ls_notif-last_changed_at = lv_timestamp.

      lt_notif_recipients = VALUE #( FOR <ls_rec>
      IN lt_recipients
      INDEX INTO lv_index
      ( id = <ls_csrequest>-id
      notiftype = lc_asg_notification
      recipienttype = lc_recipient_to
      log_item = CONV zjs_de_item( lv_index )
      recipientaddr = <ls_rec>
      local_created_by = sy-uname
      local_created_at = lv_timestamp
      local_last_changed_by = sy-uname
      local_last_changed_at = lv_timestamp
      last_changed_at = lv_timestamp
      )
      ).

      lt_notif_recipients_aux = VALUE #( FOR <ls_rec2>
      IN lt_recip_cc
      INDEX INTO lv_index2
      ( id = <ls_csrequest>-id
      notiftype = lc_asg_notification
      recipienttype = lc_recipient_cc
      log_item = CONV zjs_de_item( lv_index2 )
      recipientaddr = <ls_rec2>
      local_created_by = sy-uname
      local_created_at = lv_timestamp
      local_last_changed_by = sy-uname
      local_last_changed_at = lv_timestamp
      last_changed_at = lv_timestamp
      )
      ).
      APPEND LINES OF lt_notif_recipients_aux TO lt_notif_recipients.

      DELETE FROM zdjs_csr_not_i WHERE id = @<ls_csrequest>-id AND notiftype = @lc_asg_notification.
      DELETE FROM zdjs_csr_notif WHERE id = @<ls_csrequest>-id AND notiftype = @lc_asg_notification.
      INSERT zdjs_csr_notif FROM @ls_notif.
      INSERT zdjs_csr_not_i FROM TABLE @lt_notif_recipients.

      DATA(lv_aux) = |{ <ls_csrequest>-csrnr ALPHA = OUT }|.
      MESSAGE i270(zjs_msg_gap33) WITH lv_aux INTO lv_msg. "A notif. was gen. to Assignee for req. &1.
      APPEND VALUE #(
      %key = <ls_csrequest>-%key
      %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success text = lv_msg )
      ) TO reported-csrequest.
      "SGUTIER7 01:18:08 ----------} send notification





    ENDLOOP. "LOOP AT lt_csrequests ASSIGNING FIELD-SYMBOL(<ls_csrequest>).

    " update data with Assigned status
    MODIFY ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    UPDATE FIELDS ( csrhstatus assignee )
    WITH lt_csr_for_update.

    " read changed data for action result
    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    ALL FIELDS WITH
    CORRESPONDING #( lt_csrequests )
    RESULT DATA(lt_csrequests_assigned).

    " set action result
    result = VALUE #( FOR ls_csrequest IN lt_csrequests_assigned ( %tky = ls_csrequest-%tky
    %param = ls_csrequest ) ).

  ENDMETHOD.

  METHOD HoldPORequest.

    DATA(lt_keys_to_switch) = keys.

    " read relevant CSR instance data (only CSR status + number + plant)
    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    FIELDS ( csrhstatus csrnr werks id )
    WITH CORRESPONDING #( lt_keys_to_switch )
    RESULT DATA(lt_csrequests).

    LOOP AT lt_csrequests ASSIGNING FIELD-SYMBOL(<ls_csrequest>).

      DATA lt_recipients TYPE zjs_tt_gpp_html_lines.
      SELECT DISTINCT useremail FROM zcjs_r_csr_email_data
      WHERE werks = @<ls_csrequest>-werks
      AND userprofile = @gc_purchasing_team
      INTO TABLE @lt_recipients.       "#EC CI_SEL_NESTED "#EC CI_SUBRC

      IF lines( lt_recipients ) = 0.

        MESSAGE i226(zjs_msg_gap33) WITH <ls_csrequest>-werks INTO DATA(lv_msg). "No Purch. Team recipients found for plant &1.
        APPEND VALUE #(
        %key = <ls_csrequest>-%key
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
        ) TO reported-csrequest.
        CONTINUE.
      ENDIF.


      "SGUTIER7 01:18:08 ----------{ send notification
      "make sure update comes first and then notification

      CONSTANTS:
        lc_pur_notification       TYPE c LENGTH 1 VALUE 'P',
        lc_notification_generated TYPE c LENGTH 1 VALUE 'G',
        lc_recipient_to           TYPE c LENGTH 1 VALUE '1'.
      DATA ls_notif TYPE zdjs_csr_notif.
      DATA lt_notif_recipients TYPE STANDARD TABLE OF zdjs_csr_not_i.

      GET TIME STAMP FIELD DATA(lv_timestamp).
      ls_notif-id = <ls_csrequest>-id.
      ls_notif-notiftype = lc_pur_notification.
      ls_notif-status = lc_notification_generated.
      ls_notif-local_created_by = sy-uname.
      ls_notif-local_created_at = lv_timestamp.
      ls_notif-local_last_changed_by = sy-uname.
      ls_notif-local_last_changed_at = lv_timestamp.
      ls_notif-last_changed_at = lv_timestamp.

      lt_notif_recipients = VALUE #( FOR <ls_rec>
      IN lt_recipients
      INDEX INTO lv_index
      ( id = <ls_csrequest>-id
      notiftype = lc_pur_notification
      recipienttype = lc_recipient_to
      log_item = CONV zjs_de_item( lv_index )
      recipientaddr = <ls_rec>
      local_created_by = sy-uname
      local_created_at = lv_timestamp
      local_last_changed_by = sy-uname
      local_last_changed_at = lv_timestamp
      last_changed_at = lv_timestamp
      )
      ).
      DELETE FROM zdjs_csr_not_i WHERE id = @<ls_csrequest>-id AND notiftype = @lc_pur_notification.
      DELETE FROM zdjs_csr_notif WHERE id = @<ls_csrequest>-id AND notiftype = @lc_pur_notification.
      INSERT zdjs_csr_notif FROM @ls_notif.
      INSERT zdjs_csr_not_i FROM TABLE @lt_notif_recipients.

      DATA(lv_aux) = |{ <ls_csrequest>-csrnr ALPHA = OUT }|.
      MESSAGE i269(zjs_msg_gap33) WITH lv_aux INTO lv_msg. "A notif. was gen. to Pur. Team for req. &1.
      APPEND VALUE #(
      %key = <ls_csrequest>-%key
      %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success text = lv_msg )
      ) TO reported-csrequest.


      "SGUTIER7 01:18:08 ----------} send notification


    ENDLOOP. "LOOP AT lt_csrequests ASSIGNING FIELD-SYMBOL(<ls_csrequest>).


    " read changed data for action result
    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    ALL FIELDS WITH
    CORRESPONDING #( lt_csrequests )
    RESULT DATA(lt_csrequests_hldpo).

    " set action result
    result = VALUE #( FOR ls_csrequest IN lt_csrequests_hldpo ( %tky = ls_csrequest-%tky
    %param = ls_csrequest ) ).


  ENDMETHOD.

  METHOD get_instance_features.


    DATA: ls_features TYPE gty_s_features.

    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest FIELDS ( werks csrhstatus assignee localcreatedby ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_csrequest_data).

    LOOP AT lt_csrequest_data ASSIGNING FIELD-SYMBOL(<ls_csrequest_data>).

      ls_features = det_instance_features( CORRESPONDING #( <ls_csrequest_data> ) ).

      IF <ls_csrequest_data>-%is_draft = if_abap_behv=>mk-on.
        ls_features-submit = if_abap_behv=>fc-o-disabled.
        ls_features-assign = if_abap_behv=>fc-o-disabled.
        ls_features-setonhold = if_abap_behv=>fc-o-disabled.
        ls_features-setopen = if_abap_behv=>fc-o-disabled.
        " ls_features-process = if_abap_behv=>fc-o-disabled.
        ls_features-applychanges = if_abap_behv=>fc-o-disabled.
        ls_features-checkrules = if_abap_behv=>fc-o-disabled.
        ls_features-hold_po = if_abap_behv=>fc-o-disabled.
        ls_features-cancel = if_abap_behv=>fc-o-disabled.
        ls_features-delete = if_abap_behv=>fc-o-disabled.
        ls_features-edit = if_abap_behv=>fc-o-disabled.
      ENDIF. "IF ls_csrequest_data-%is_draft = if_abap_behv=>mk-on.

      INSERT VALUE #(
      %is_draft = <ls_csrequest_data>-%is_draft
      id = <ls_csrequest_data>-id
      %action-submitrequest = ls_features-submit
      %action-assignrequest = ls_features-assign
      %action-setonhold = ls_features-setonhold
      %action-setopen = ls_features-setopen
      " %action-processrequest = ls_features-process
      %action-applychanges = ls_features-applychanges
      %action-checkrules = ls_features-checkrules
      %action-cancelrequest = ls_features-cancel
      %delete = ls_features-delete
      %action-holdporequest = ls_features-hold_po
      %action-edit = ls_features-edit
      %field-csrhstatus = ls_features-edit_csrhstatus
      %field-initindicator = ls_features-edit_initindicator
      %field-modeindicator = ls_features-edit_modeindicator
      %field-assignee = ls_features-edit_assignee
      ) INTO TABLE result.

    ENDLOOP. "LOOP AT lt_csrequest_data INTO DATA(ls_csrequest_data).


  ENDMETHOD.

  METHOD det_instance_features.

    DATA: lv_only_display        TYPE abap_bool VALUE abap_false,
          lv_is_master_data_team TYPE abap_bool VALUE abap_false,
          lv_is_requestor        TYPE abap_bool VALUE abap_false,
          lv_is_asignee          TYPE abap_bool VALUE abap_false,
          lv_is_purchasing_team  TYPE abap_bool VALUE abap_false,
          lv_is_support_team     TYPE abap_bool VALUE abap_false.


    SELECT COUNT(*) FROM zcjs_r_csr_auth_data( p_werks = @is_csrequest_fields-werks,
                                               p_uname = 'PPANDIT'  ) "------------------Injected by me
    WHERE accessindicator = @gc_master_data_team
    INTO @DATA(lv_profile_mdt).        "#EC CI_SEL_NESTED "#EC CI_SUBRC

    SELECT COUNT(*) FROM zcjs_r_csr_auth_data( p_werks = @is_csrequest_fields-werks,
                                               p_uname = 'PPANDIT'  ) "------------------Injected by me
    WHERE accessindicator = @gc_purchasing_team
    INTO @DATA(lv_profile_pur).        "#EC CI_SEL_NESTED "#EC CI_SUBRC

    SELECT COUNT(*) FROM zcjs_r_csr_auth_data( p_werks = @is_csrequest_fields-werks,
                                               p_uname = 'PPANDIT'  ) "------------------Injected by me
    WHERE accessindicator = @gc_support_admin
    INTO @DATA(lv_profile_adm).        "#EC CI_SEL_NESTED "#EC CI_SUBRC



    IF lv_profile_mdt GT 0.
      lv_is_master_data_team = abap_true.
    ENDIF.

    IF lv_profile_pur GT 0.
      lv_is_purchasing_team = abap_true.
    ENDIF.

    IF lv_profile_adm GT 0.
      lv_is_support_team = abap_true.
    ENDIF.

    IF is_csrequest_fields-localcreatedby = sy-uname.
      lv_is_requestor = abap_true.
    ENDIF.

    IF is_csrequest_fields-assignee = sy-uname.
      lv_is_asignee = abap_true.
    ENDIF.


    CASE is_csrequest_fields-csrhstatus.

      WHEN gc_csr_h_status_new. "Draft

        IF lv_is_requestor = abap_true OR lv_is_master_data_team = abap_true OR lv_is_support_team = abap_true.
          rs_features-submit = if_abap_behv=>fc-o-enabled.
          rs_features-assign = if_abap_behv=>fc-o-disabled.
          rs_features-setonhold = if_abap_behv=>fc-o-disabled.
          rs_features-setopen = if_abap_behv=>fc-o-disabled.
          " rs_features-process = if_abap_behv=>fc-o-disabled.
          rs_features-applychanges = if_abap_behv=>fc-o-disabled.
          rs_features-hold_po = if_abap_behv=>fc-o-disabled.
          rs_features-cancel = if_abap_behv=>fc-o-disabled.
          rs_features-delete = if_abap_behv=>fc-o-enabled.
          rs_features-edit = if_abap_behv=>fc-o-enabled.
        ELSE."IF lv_is_requestor = abap_true OR lv_is_master_data_team = abap_true or lv_is_support_team = abap_true.
          lv_only_display = abap_true.
        ENDIF."IF lv_is_requestor = abap_true OR lv_is_master_data_team = abap_true or lv_is_support_team = abap_true.

      WHEN gc_csr_h_status_open.

        IF lv_is_master_data_team = abap_true OR lv_is_support_team = abap_true.
          rs_features-submit = if_abap_behv=>fc-o-disabled.
          rs_features-assign = if_abap_behv=>fc-o-enabled.
          rs_features-setonhold = if_abap_behv=>fc-o-enabled.
          rs_features-setopen = if_abap_behv=>fc-o-disabled.
          " rs_features-process = if_abap_behv=>fc-o-enabled.
          rs_features-applychanges = if_abap_behv=>fc-o-enabled.
          rs_features-hold_po = if_abap_behv=>fc-o-enabled.
          rs_features-cancel = if_abap_behv=>fc-o-enabled.
          rs_features-delete = if_abap_behv=>fc-o-disabled.
          rs_features-edit = if_abap_behv=>fc-o-enabled.
        ELSE."IF lv_is_master_data_team = abap_true or lv_is_support_team = abap_true.
          lv_only_display = abap_true.
        ENDIF."IF lv_is_master_data_team = abap_true or lv_is_support_team = abap_true.


      WHEN gc_csr_h_status_onhold.

        IF lv_is_master_data_team = abap_true OR lv_is_support_team = abap_true.
          rs_features-submit = if_abap_behv=>fc-o-disabled.
          rs_features-assign = if_abap_behv=>fc-o-disabled.
          rs_features-setonhold = if_abap_behv=>fc-o-disabled.
          rs_features-setopen = if_abap_behv=>fc-o-enabled.
          " rs_features-process = if_abap_behv=>fc-o-disabled.
          rs_features-applychanges = if_abap_behv=>fc-o-disabled.
          rs_features-hold_po = if_abap_behv=>fc-o-disabled.
          rs_features-cancel = if_abap_behv=>fc-o-disabled.
          rs_features-delete = if_abap_behv=>fc-o-disabled.
          rs_features-edit = if_abap_behv=>fc-o-disabled.
        ELSE."IF lv_is_master_data_team = abap_true or lv_is_support_team = abap_true.
          lv_only_display = abap_true.
        ENDIF."IF lv_is_master_data_team = abap_true or lv_is_support_team = abap_true.

      WHEN gc_csr_h_status_assig.

        IF lv_is_asignee = abap_true OR lv_is_master_data_team = abap_true OR lv_is_support_team = abap_true.
          rs_features-submit = if_abap_behv=>fc-o-disabled.
          IF lv_is_master_data_team = abap_true OR lv_is_support_team = abap_true.
            rs_features-assign = if_abap_behv=>fc-o-enabled.
          ELSE. "IF lv_is_master_data_team = abap_true or lv_is_support_team = abap_true.
            rs_features-assign = if_abap_behv=>fc-o-disabled.
          ENDIF."IF lv_is_master_data_team = abap_true or lv_is_support_team = abap_true.
          rs_features-setonhold = if_abap_behv=>fc-o-enabled.
          rs_features-setopen = if_abap_behv=>fc-o-disabled.
          " rs_features-process = if_abap_behv=>fc-o-enabled.
          rs_features-applychanges = if_abap_behv=>fc-o-enabled.
          rs_features-hold_po = if_abap_behv=>fc-o-enabled.
          rs_features-cancel = if_abap_behv=>fc-o-enabled.
          rs_features-delete = if_abap_behv=>fc-o-disabled.
          rs_features-edit = if_abap_behv=>fc-o-enabled.
        ELSE."IF lv_is_asignee = abap_true OR lv_is_master_data_team = abap_true or lv_is_support_team = abap_true.
          lv_only_display = abap_true.
        ENDIF. "IF lv_is_asignee = abap_true OR lv_is_master_data_team = abap_true or lv_is_support_team = abap_true.


      WHEN gc_csr_h_status_hold_po.

        IF lv_is_asignee = abap_true OR lv_is_master_data_team = abap_true OR lv_is_support_team = abap_true.
          rs_features-submit = if_abap_behv=>fc-o-disabled.
          IF lv_is_master_data_team = abap_true OR lv_is_support_team = abap_true.
            rs_features-assign = if_abap_behv=>fc-o-enabled.
          ELSE. "IF lv_is_master_data_team = abap_true or lv_is_support_team = abap_true.
            rs_features-assign = if_abap_behv=>fc-o-disabled.
          ENDIF."IF lv_is_master_data_team = abap_true or lv_is_support_team = abap_true.
          rs_features-setonhold = if_abap_behv=>fc-o-enabled.
          rs_features-setopen = if_abap_behv=>fc-o-disabled.
          " rs_features-process = if_abap_behv=>fc-o-enabled.
          rs_features-applychanges = if_abap_behv=>fc-o-enabled.
          rs_features-hold_po = if_abap_behv=>fc-o-enabled.
          rs_features-cancel = if_abap_behv=>fc-o-enabled.
          rs_features-delete = if_abap_behv=>fc-o-disabled.
          rs_features-edit = if_abap_behv=>fc-o-enabled.
        ELSE."IF lv_is_asignee = abap_true OR lv_is_master_data_team = abap_true or lv_is_support_team = abap_true.
          lv_only_display = abap_true.
        ENDIF. "IF lv_is_asignee = abap_true OR lv_is_master_data_team = abap_true or lv_is_support_team = abap_true.



      WHEN gc_csr_h_status_closed OR gc_csr_h_status_cancelled.

        lv_only_display = abap_true.

      WHEN OTHERS. "wrong status for header

        IF lv_is_support_team = abap_true.
          rs_features-submit = if_abap_behv=>fc-o-disabled.
          rs_features-assign = if_abap_behv=>fc-o-disabled.
          rs_features-setonhold = if_abap_behv=>fc-o-disabled.
          rs_features-setopen = if_abap_behv=>fc-o-disabled.
          " rs_features-process = if_abap_behv=>fc-o-disabled.
          rs_features-applychanges = if_abap_behv=>fc-o-disabled.
          rs_features-hold_po = if_abap_behv=>fc-o-disabled.
          rs_features-cancel = if_abap_behv=>fc-o-enabled.
          rs_features-delete = if_abap_behv=>fc-o-enabled.
          rs_features-edit = if_abap_behv=>fc-o-enabled.
        ELSE."IF lv_is_purchasing_team = abap_true OR lv_is_master_data_team = abap_true or lv_is_support_team = abap_true.
          lv_only_display = abap_true.
        ENDIF."IF lv_is_purchasing_team = abap_true OR lv_is_master_data_team = abap_true or lv_is_support_team = abap_true.


    ENDCASE.


    IF lv_only_display = abap_true.

      rs_features-submit = if_abap_behv=>fc-o-disabled.
      rs_features-assign = if_abap_behv=>fc-o-disabled.
      rs_features-setonhold = if_abap_behv=>fc-o-disabled.
      rs_features-setopen = if_abap_behv=>fc-o-disabled.
      " rs_features-process = if_abap_behv=>fc-o-disabled.
      rs_features-applychanges = if_abap_behv=>fc-o-disabled.
      rs_features-hold_po = if_abap_behv=>fc-o-disabled.
      rs_features-cancel = if_abap_behv=>fc-o-disabled.
      rs_features-delete = if_abap_behv=>fc-o-disabled.
      rs_features-edit = if_abap_behv=>fc-o-disabled.

    ENDIF."IF lv_only_display = abap_true.


    " rs_features-checkrules = rs_features-process.
    rs_features-checkrules = rs_features-applychanges.




    "SGUTIER7 16:41:19 ----------{ validation: user status assigned and simulation run
    " SELECT SINGLE totalerrors FROM zplm_r_csr_features_proc WHERE csruuid = @is_csrequest_fields-id
    SELECT SINGLE missingsimulations FROM zcjs_r_csr_features_proc WHERE csruuid = @is_csrequest_fields-id
    INTO @DATA(lv_totalerrors).
    IF lv_totalerrors NE 0.
      " rs_features-process = if_abap_behv=>fc-o-disabled.
      rs_features-applychanges = if_abap_behv=>fc-o-disabled.
    ENDIF.
    "SGUTIER7 16:41:19 ----------} validation: user status assigned and simulation run



    IF lv_is_support_team = abap_true.
      rs_features-edit_csrhstatus = if_abap_behv=>fc-f-unrestricted.
      rs_features-edit_initindicator = if_abap_behv=>fc-f-unrestricted.
      rs_features-edit_modeindicator = if_abap_behv=>fc-f-unrestricted.
      rs_features-edit_assignee = if_abap_behv=>fc-f-unrestricted.
    ELSE."IF lv_is_support_team = abap_true.
      rs_features-edit_csrhstatus = if_abap_behv=>fc-f-read_only.
      rs_features-edit_initindicator = if_abap_behv=>fc-f-read_only.
      rs_features-edit_modeindicator = if_abap_behv=>fc-f-read_only.
      rs_features-edit_assignee = if_abap_behv=>fc-f-read_only.
    ENDIF."IF lv_is_support_team = abap_true.


  ENDMETHOD.

  METHOD AssignCSRNumber.

    DATA lt_csr_for_determine TYPE TABLE FOR UPDATE zcjs_i_csr_head.


    "SGUTIER7 21:01:44 ----------{ read relevant CSR instance data
    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    FIELDS ( csrnr csrhstatus werks )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_csrequests).

    DELETE lt_csrequests WHERE csrnr IS NOT INITIAL.

    CHECK lt_csrequests IS NOT INITIAL.
    "SGUTIER7 21:01:44 ----------} read relevant CSR instance data


    LOOP AT lt_csrequests ASSIGNING FIELD-SYMBOL(<ls_csrequest>).

      "SGUTIER7 18:07:59 ----------{ determine if current user is MDT or external
      "current user=MDT? -> open
      "current user->EXT -> draft

      DATA lv_is_master_data_team TYPE abap_bool VALUE abap_false.
      DATA lv_is_admin TYPE abap_bool VALUE abap_false.
      DATA lv_is_external TYPE abap_bool VALUE abap_false.

      SELECT FROM zcjs_r_csr_auth_data( p_werks = @<ls_csrequest>-werks,
                                               p_uname = 'PPANDIT'  ) "------------------Injected by me
      FIELDS accessindicator, MAX( priority ) AS priority
      GROUP BY accessindicator
      INTO TABLE @DATA(lt_profiles).   "#EC CI_SEL_NESTED "#EC CI_SUBRC

      IF line_exists( lt_profiles[ accessindicator = gc_support_admin ] ).
        lv_is_admin = abap_true.
      ELSE.
        lv_is_admin = abap_false.
      ENDIF.

      IF line_exists( lt_profiles[ accessindicator = gc_master_data_team ] ).
        lv_is_master_data_team = abap_true.
      ELSE.
        lv_is_master_data_team = abap_false.
      ENDIF.

      IF line_exists( lt_profiles[ accessindicator = gc_external_user ] ).
        lv_is_external = abap_true.
      ELSE.
        lv_is_external = abap_false.
      ENDIF.

      CHECK lv_is_master_data_team = abap_true OR lv_is_external = abap_true OR lv_is_admin = abap_true.

      "SGUTIER7 18:07:59 ----------} determine if current user is MDT or external


      "SGUTIER7 18:15:16 ----------{ determine range interval and initial status
      "based on current user profile
      CONSTANTS: lc_init_internal TYPE c LENGTH 1 VALUE 'I', "Initiated internally
                 lc_init_external TYPE c LENGTH 1 VALUE 'E', "Initiated externally
                 lc_range_draft   TYPE zjs_de_nrnr VALUE '02',
                 lc_range_open    TYPE zjs_de_nrnr VALUE '01',
                 lc_object        TYPE zjs_de_nrobj VALUE 'ZPLM_CSR'.

      DATA: lv_range_id       TYPE zjs_de_nrnr,
            lv_status_id      TYPE c LENGTH 2,
            lv_init_indicator TYPE c LENGTH 1.

      IF lv_is_master_data_team = abap_true OR lv_is_admin = abap_true.
        lv_status_id = gc_csr_h_status_open.
        lv_range_id = lc_range_open.
        lv_init_indicator = lc_init_internal.
      ELSEIF lv_is_external = abap_true.
        lv_status_id = gc_csr_h_status_new.
        lv_range_id = lc_range_draft.
        lv_init_indicator = lc_init_external.
      ENDIF.
      "SGUTIER7 18:15:16 ----------} determine range interval and initial status


      "SGUTIER7 18:10:26 ----------{ get request number based on range interval
      "1)generate number in interval
      "2)assign number and status to update table

      TRY.
          cl_numberrange_runtime=>number_get( EXPORTING nr_range_nr = lv_range_id
          object = lc_object "'ZPLM_CSR'
          IMPORTING number = DATA(lv_number)
          returncode = DATA(lv_rcode) ).
        CATCH cx_root.
          lv_rcode = 'E'.
      ENDTRY.
      IF lv_rcode IS INITIAL.
        <ls_csrequest>-csrnr = lv_number+8.

        APPEND VALUE #( %tky = <ls_csrequest>-%tky
        csrnr = <ls_csrequest>-csrnr
        csrhstatus = lv_status_id
        initindicator = lv_init_indicator
        modeindicator = gc_mode-background
        ) TO lt_csr_for_determine.
      ENDIF.

      "SGUTIER7 18:10:26 ----------} get request number based on range interval


    ENDLOOP."LOOP AT lt_csrequests ASSIGNING FIELD-SYMBOL(<ls_csrequest>).


    "SGUTIER7 18:13:35 ----------{ update data with Request Number + Status
    MODIFY ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    UPDATE FIELDS ( csrnr csrhstatus initindicator modeindicator )
    WITH lt_csr_for_determine.
    "SGUTIER7 18:13:35 ----------} update data with Request Number + Status


  ENDMETHOD.

  METHOD checkRules.

    "SGUTIER7 21:38:47 ----------{ read relevant CSR instance data
    "(only CSR status + number + plant + materials)
    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_requests)
    ENTITY csrequest BY \_item FIELDS ( csrid matnr currentstatus targetstatus ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_items).
    "SGUTIER7 21:38:47 ----------} read relevant CSR instance data


    "SGUTIER7 13:49:52 ----------{ check rules and generate log entries
    DATA lv_result TYPE boole_d.
    CONSTANTS: BEGIN OF c_suggest,
                 yes TYPE c LENGTH 1 VALUE 'Y',
                 no  TYPE c LENGTH 1 VALUE 'N',
               END OF c_suggest.
    DATA lt_simulation TYPE STANDARD TABLE OF zdjs_csr_sim.
    SORT lt_items BY csrid.
    LOOP AT lt_requests ASSIGNING FIELD-SYMBOL(<ls_request>).

      LOOP AT lt_items ASSIGNING FIELD-SYMBOL(<ls_items_to_check>) WHERE csrid = <ls_request>-id .

        APPEND INITIAL LINE TO lt_simulation ASSIGNING FIELD-SYMBOL(<ls_simulation>).
        <ls_simulation>-matnr = <ls_items_to_check>-matnr.
        <ls_simulation>-werks = <ls_request>-werks.
        <ls_simulation>-current_status = <ls_items_to_check>-currentstatus.
        <ls_simulation>-target_status = <ls_items_to_check>-targetstatus.
        <ls_simulation>-simulation_id = <ls_items_to_check>-csrid.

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



        <ls_simulation>-local_created_by = <ls_request>-localcreatedby.
        <ls_simulation>-local_created_at = <ls_request>-localcreatedat.
        <ls_simulation>-local_last_changed_by = <ls_request>-locallastchangedby.
        <ls_simulation>-local_last_changed_at = <ls_request>-locallastchangedat.
        <ls_simulation>-last_changed_at = <ls_request>-lastchangedat.

      ENDLOOP."LOOP AT lt_items ASSIGNING FIELD-SYMBOL(<ls_items_to_check>).

    ENDLOOP."LOOP AT lt_requests ASSIGNING FIELD-SYMBOL(<ls_request>).

    "SGUTIER7 13:49:52 ----------} check rules and generate log entries



    "SGUTIER7 00:38:50 ----------{ reduction: concatenation of multiple row values into one string
    "select only possible after method "assess_item", where log is filled

*    "---RequireUncomment---------------------------------------------------------------------------------------------------------------------------------
*    IF lt_simulation IS NOT INITIAL.
*    SELECT FROM zplm_r_csr_issues_data2
*    FIELDS csrid, matnr, ruletype, iconid
*    FOR ALL ENTRIES IN @lt_simulation
*    WHERE csrid = @lt_simulation-simulation_id
*    AND matnr = @lt_simulation-matnr
*    INTO TABLE @DATA(lt_rule_types).
*    ENDIF."IF lt_simulation IS NOT INITIAL.
*
*    SORT lt_rule_types BY csrid matnr ruletype.
*    LOOP AT lt_simulation ASSIGNING <ls_simulation>.
*    LOOP AT lt_rule_types ASSIGNING FIELD-SYMBOL(<ls_rule_types>) WHERE csrid = <ls_simulation>-simulation_id AND matnr = <ls_simulation>-matnr.
*    IF <ls_simulation>-issues IS INITIAL.
*    <ls_simulation>-issues = <ls_rule_types>-iconid.
*    ELSE.
*    <ls_simulation>-issues = <ls_simulation>-issues && ',' && <ls_rule_types>-iconid.
*    ENDIF.
*    ENDLOOP."LOOP AT lt_rule_types ASSIGNING FIELD-SYMBOL(<ls_rule_types>) WHERE csrid = <ls_simulation>-simulation_id AND matnr = <ls_simulation>-matnr.
*    ENDLOOP."LOOP AT lt_simulation ASSIGNING <ls_simulation>.
*    "SGUTIER7 00:38:50 ----------} reduction: concatenation of multiple row values into one string
*    "---RequireUncomment---------------------------------------------------------------------------------------------------------------------------------


    "SGUTIER7 00:38:50 ----------{ reduction: concatenation of multiple row values into one string for header
    "select only possible after method "assess_item", where log is filled

*    "---RequireUncomment---------------------------------------------------------------------------------------------------------------------------------
*    IF lt_requests IS NOT INITIAL.
*    SELECT FROM zplm_r_csr_issues_h_data2
*    FIELDS csrid, ruletype, iconid
*    FOR ALL ENTRIES IN @lt_requests
*    WHERE csrid = @lt_requests-id
*    INTO TABLE @DATA(lt_rule_types_h).
*    ENDIF."IF lt_requests IS NOT INITIAL.
*
*    SORT lt_rule_types_h BY csrid ruletype.
*    LOOP AT lt_requests ASSIGNING FIELD-SYMBOL(<ls_requests>).
*    CLEAR <ls_requests>-issues.
*    LOOP AT lt_rule_types_h ASSIGNING FIELD-SYMBOL(<ls_rule_types_h>) WHERE csrid = <ls_requests>-id.
*    IF <ls_requests>-issues IS INITIAL.
*    <ls_requests>-issues = <ls_rule_types_h>-iconid.
*    ELSE.
*    <ls_requests>-issues = <ls_requests>-issues && ',' && <ls_rule_types_h>-iconid.
*    ENDIF.
*    ENDLOOP."LOOP AT lt_rule_types_h ASSIGNING FIELD-SYMBOL(<ls_rule_types_h>) WHERE csrid = <ls_requests>-id.
*    ENDLOOP."LOOP AT lt_requests ASSIGNING FIELD-SYMBOL(<ls_requests>).
*    "SGUTIER7 00:38:50 ----------} reduction: concatenation of multiple row values into one string for header
*    "---RequireUncomment---------------------------------------------------------------------------------------------------------------------------------




    "SGUTIER7 01:54:12 ----------{ update header entities with "issues" field
    "prepare update table
*    "---RequireUncomment---------------------------------------------------------------------------------------------------------------------------------
*    DATA lt_csr_for_update TYPE TABLE FOR UPDATE zcjs_i_csr_head.
*    LOOP AT lt_requests ASSIGNING <ls_requests>.
*    APPEND VALUE #( %tky = <ls_requests>-%tky
*    issues = <ls_requests>-issues
*    ) TO lt_csr_for_update.
*    ENDLOOP.
*
*    " update data with issues
*    MODIFY ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
*    ENTITY csrequest
*    UPDATE FIELDS ( issues )
*    WITH lt_csr_for_update.
*    "SGUTIER7 01:54:12 ----------} update header entities with "issues" field
*    "---RequireUncomment---------------------------------------------------------------------------------------------------------------------------------


    "SGUTIER7 03:34:04 ----------{ save cockpit simulation entries
    MODIFY zdjs_csr_sim FROM TABLE @lt_simulation.
    IF sy-subrc IS NOT INITIAL.
      MESSAGE i251(zjs_msg_gap33) INTO DATA(lv_msg). ""Program error: DB operation failed.
      APPEND VALUE #(
      %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
      ) TO reported-csrequest.
    ENDIF."IF sy-subrc EQ 0."INSERT zplm_a_csr_head FROM TABLE lt_csr_head.
    "SGUTIER7 03:34:04 ----------} save cockpit simulation entries





    "SGUTIER7 03:49:24 ----------{ display log generated message
    MESSAGE i253(zjs_msg_gap33) INTO lv_msg. "Rule Analysis performed. Refresh log.
    APPEND VALUE #(
    %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success text = lv_msg )
    ) TO reported-csrequest.

    result = VALUE #( FOR <ls_req_default> IN lt_requests ( %tky = <ls_req_default>-%tky
    %param = <ls_req_default> ) ).
    "SGUTIER7 03:49:24 ----------} display log generated message


  ENDMETHOD.

  METHOD setOnHold.

    DATA lt_csr_for_update TYPE TABLE FOR UPDATE zcjs_i_csr_head.

    " read relevant CSR instance data (only CSR status)
    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    FIELDS ( csrhstatus )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_csrequests).

    LOOP AT lt_csrequests ASSIGNING FIELD-SYMBOL(<ls_csrequest>).
      APPEND VALUE #( %tky = <ls_csrequest>-%tky
      csrhstatus = gc_csr_h_status_onhold
      ) TO lt_csr_for_update.
    ENDLOOP.

    " update data with On Hold status
    MODIFY ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    UPDATE FIELDS ( csrhstatus )
    WITH lt_csr_for_update.

    " read changed data for action result
    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    ALL FIELDS WITH
    CORRESPONDING #( lt_csrequests )
    RESULT DATA(lt_csrequests_onhold).

    " set action result
    result = VALUE #( FOR ls_csrequest IN lt_csrequests_onhold ( %tky = ls_csrequest-%tky
    %param = ls_csrequest ) ).

  ENDMETHOD.

  METHOD setOpen.

    DATA lt_csr_for_update TYPE TABLE FOR UPDATE zcjs_i_csr_head.

    " read relevant CSR instance data (only CSR status)
    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    FIELDS ( csrhstatus assignee )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_csrequests).


    DATA: lv_csr_h_status TYPE c LENGTH 2.

    LOOP AT lt_csrequests ASSIGNING FIELD-SYMBOL(<ls_csrequest>).

      IF <ls_csrequest>-assignee IS INITIAL.
        lv_csr_h_status = gc_csr_h_status_open.
      ELSE.
        lv_csr_h_status = gc_csr_h_status_assig.
      ENDIF.

      APPEND VALUE #( %tky = <ls_csrequest>-%tky
      csrhstatus = lv_csr_h_status
      ) TO lt_csr_for_update.
    ENDLOOP.

    " update data with On Hold status
    MODIFY ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    UPDATE FIELDS ( csrhstatus )
    WITH lt_csr_for_update.

    " read changed data for action result
    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    ALL FIELDS WITH
    CORRESPONDING #( lt_csrequests )
    RESULT DATA(lt_csrequests_open).

    " set action result
    result = VALUE #( FOR ls_csrequest IN lt_csrequests_open ( %tky = ls_csrequest-%tky
    %param = ls_csrequest ) ).

  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD DeleteNotifications.


    "SGUTIER7 11:09:35 ----------{ prepare range to delete
    DATA:
    lt_csrid_range TYPE RANGE OF sysuuid_x16.
    lt_csrid_range = VALUE #( FOR <ls_csr> IN keys (
    sign = 'I'
    option = 'EQ'
    low = <ls_csr>-id
    "high = <ls_csrnr>-high
    ) ).
    "SGUTIER7 11:09:35 ----------} prepare range to delete

    "SGUTIER7 11:11:34 ----------{ delete related notification entries
    DELETE FROM zdjs_csr_not_i WHERE id IN @lt_csrid_range. "#EC CI_SUBRC
    DELETE FROM zdjs_csr_notif WHERE id IN @lt_csrid_range. "#EC CI_SUBRC
    "SGUTIER7 11:11:34 ----------} delete related notification entries


  ENDMETHOD.

  METHOD precheck_cba_Item.

    "SGUTIER7 07:45:54 ----------{ get header info: plant
    CHECK entities IS NOT INITIAL.
    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest FIELDS ( id werks ) WITH CORRESPONDING #( entities )
    RESULT DATA(lt_header).
    "SGUTIER7 07:45:54 ----------} get header info: plant


    "SGUTIER7 07:58:06 ----------{ prepare For All Entries table with key fields of cockpit view
    TYPES: BEGIN OF ty_cpt_key,
             matnr TYPE matnr,
             werks TYPE werks_d,
           END OF ty_cpt_key,
           ty_t_cpt_key TYPE STANDARD TABLE OF ty_cpt_key.
    DATA: lt_cpt_key TYPE ty_t_cpt_key.
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_entity1>).
      LOOP AT <ls_entity1>-%target ASSIGNING FIELD-SYMBOL(<ls_target1>).
        APPEND INITIAL LINE TO lt_cpt_key ASSIGNING FIELD-SYMBOL(<ls_cpt_key>).
        <ls_cpt_key>-werks = lt_header[ id = <ls_entity1>-id ]-werks .
        <ls_cpt_key>-matnr = <ls_target1>-matnr.
      ENDLOOP."LOOP AT <ls_entity>-%target ASSIGNING FIELD-SYMBOL(<ls_target>).
    ENDLOOP."LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_entity>).
    DELETE ADJACENT DUPLICATES FROM lt_cpt_key COMPARING ALL FIELDS.
    CHECK lt_cpt_key IS NOT INITIAL.
    "SGUTIER7 07:58:06 ----------} prepare For All Entries table with key fields of cockpit view




    "SGUTIER7 08:00:49 ----------{ get ongoing requests for current materials
    SELECT FROM zcjs_i_csr_cpit2
    FIELDS matnr, werks, csrnr, mmsta, csrhstatus
    FOR ALL ENTRIES IN @lt_cpt_key
    WHERE matnr = @lt_cpt_key-matnr
    AND werks = @lt_cpt_key-werks
    INTO TABLE @DATA(lt_ongoing).      "#EC CI_SEL_NESTED "#EC CI_SUBRC
    CHECK lt_ongoing IS NOT INITIAL.
    "SGUTIER7 08:00:49 ----------} get ongoing requests for current materials





    "SGUTIER7 08:08:36 ----------{ identify taken entries to report error
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_entity2>).
      LOOP AT <ls_entity2>-%target ASSIGNING FIELD-SYMBOL(<ls_target2>).

        DATA(lv_csrnr) = lt_ongoing[ matnr = <ls_target2>-matnr werks = lt_header[ id = <ls_entity2>-id ]-werks ]-csrnr.
        DATA(lv_status) = lt_ongoing[ matnr = <ls_target2>-matnr werks = lt_header[ id = <ls_entity2>-id ]-werks ]-csrhstatus.
        IF lv_csrnr IS NOT INITIAL
        AND lv_status NE gc_csr_h_status_closed
        AND lv_status NE gc_csr_h_status_cancelled
        AND lv_status NE gc_csr_h_status_new.

          DATA(lv_aux) = |{ lv_csrnr ALPHA = OUT }|.
          APPEND VALUE #(
          %cid = <ls_target2>-%cid
          %is_draft = <ls_target2>-%is_draft
          %msg = new_message( id = 'ZPLM_GAP33'
          number = 202 "&1 already exists in request &2.
          severity = if_abap_behv_message=>severity-information
          v1 = <ls_target2>-matnr
          v2 = lv_aux
          )
          %element-matnr = if_abap_behv=>mk-on

          %path-csrequest-%is_draft = <ls_target2>-%is_draft
          %path-csrequest-id = <ls_entity2>-id

          ) TO reported-csr_item.

          APPEND VALUE #(
          %cid = <ls_target2>-%cid
          %is_draft = <ls_target2>-%is_draft
          ) TO failed-csr_item.

        ENDIF."IF lv_csrnr IS NOT INITIAL AND lv_status NE gc_csr_h_status_closed or gc_csr_h_status_cancelled or gc_csr_h_status_new.

      ENDLOOP."LOOP AT <ls_entity>-%target ASSIGNING FIELD-SYMBOL(<ls_target>).

    ENDLOOP."LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_entity>).

    "SGUTIER7 08:08:36 ----------} identify taken entries to report error


  ENDMETHOD.

  METHOD get_global_features.

    "SGUTIER7 16:42:19 ----------{ get count of profiles assigned with creation option
    SELECT COUNT(*) FROM zcjs_r_csr_auth_data2
    WHERE accessindicator = @gc_master_data_team
    OR accessindicator = @gc_support_admin
    OR accessindicator = @gc_external_user
    INTO @DATA(lv_profile_count).      "#EC CI_SEL_NESTED "#EC CI_SUBRC
    "SGUTIER7 16:42:19 ----------} get count of profiles assigned with creation option



    "SGUTIER7 16:42:50 ----------{ disable "Create" action and show error message
    IF lv_profile_count IS INITIAL. "SELECT COUNT(*) FROM zplm_r_csr_auth_data2
      result-%create = if_abap_behv=>fc-o-disabled.
      MESSAGE i274(zjs_msg_gap33) INTO DATA(lv_msg). "Missing authorization to create the request.
      APPEND INITIAL LINE TO reported-%other ASSIGNING FIELD-SYMBOL(<ls_msg>).
      <ls_msg> = new_message_with_text( severity = if_abap_behv_message=>severity-information text = lv_msg ).
    ELSE.
      result-%create = if_abap_behv=>fc-o-enabled.
    ENDIF. "IF lv_profile_count IS INITIAL. "SELECT COUNT(*) FROM zplm_r_csr_auth_data2
    "SGUTIER7 16:42:50 ----------} disable "Create" action and show error message

  ENDMETHOD.

  METHOD precheck_create.

    CHECK entities IS NOT INITIAL.


    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_entity>).

      "SGUTIER7 16:42:19 ----------{ get count of profiles assigned with creation option
      SELECT COUNT(*) FROM zcjs_r_csr_auth_data2
      WHERE werks = @<ls_entity>-werks
      AND ( accessindicator = @gc_master_data_team
      OR accessindicator = @gc_support_admin
      OR accessindicator = @gc_external_user )
      INTO @DATA(lv_profile_count).    "#EC CI_SEL_NESTED "#EC CI_SUBRC
      "SGUTIER7 16:42:19 ----------} get count of profiles assigned with creation option


      "SGUTIER7 16:42:50 ----------{ disable "Create" action and show error message
      IF lv_profile_count IS INITIAL. "SELECT COUNT(*) FROM zplm_r_csr_auth_data2
        MESSAGE i275(zjs_msg_gap33) WITH <ls_entity>-werks INTO DATA(lv_msg). "You are not authorized to create in plant "&1".

        APPEND VALUE #(
        %cid = <ls_entity>-%cid
        %is_draft = <ls_entity>-%is_draft
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information text = lv_msg )
        ) TO reported-csrequest.

        APPEND VALUE #(
        %cid = <ls_entity>-%cid
        %is_draft = <ls_entity>-%is_draft
        ) TO failed-csrequest.

      ENDIF. "IF lv_profile_count IS INITIAL. "SELECT COUNT(*) FROM zplm_r_csr_auth_data2
      "SGUTIER7 16:42:50 ----------} disable "Create" action and show error message

    ENDLOOP."LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_entity>).


  ENDMETHOD.

  METHOD applyChanges.

    "SGUTIER7 17:51:50 ----------{ get input parameter for action
    DATA lt_csr_for_update TYPE TABLE FOR UPDATE zcjs_i_csr_head.
    DATA(lt_keys_to_switch) = keys.

    CHECK lt_keys_to_switch IS NOT INITIAL.
    " DATA(lv_mode_indicator) = lt_keys_to_switch[ 1 ]-%param-modeindicator.
    "SGUTIER7 17:51:50 ----------} get input parameter for action

    "SGUTIER7 21:38:47 ----------{ read relevant CSR instance data
    "(only CSR status + number + plant + materials)
    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    "ENTITY csrequest FIELDS ( id csrnr werks ) WITH CORRESPONDING #( keys )
    ENTITY csrequest ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_csrequests_o)
    ENTITY csrequest BY \_item FIELDS ( csrid matnr currentstatus targetstatus csristatus ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_items).
    "SGUTIER7 21:38:47 ----------} read relevant CSR instance data





    " CASE lv_mode_indicator.
    "
    " WHEN gc_mode-online.


    "SGUTIER7 16:49:34 ----------{ WHEN gc_mode-online.



    "SGUTIER7 10:30:48 ----------{ process approved entries online

    "SGUTIER7 13:49:52 ----------{ check rules and generate log entries
    DATA lv_result TYPE boole_d.
    CONSTANTS: BEGIN OF c_suggest,
                 yes TYPE c LENGTH 1 VALUE 'Y',
                 no  TYPE c LENGTH 1 VALUE 'N',
               END OF c_suggest.
    DATA lt_simulation TYPE STANDARD TABLE OF zdjs_csr_sim.
    SORT lt_items BY csrid.
    LOOP AT lt_csrequests_o ASSIGNING FIELD-SYMBOL(<ls_request>).

      LOOP AT lt_items ASSIGNING FIELD-SYMBOL(<ls_items_to_check>) WHERE csrid = <ls_request>-id
      " AND ( csristatus = gc_csr_i_status-approved OR csristatus = gc_csr_i_status-retry ).
      AND ( csristatus = gc_csr_i_status-approved ).

        APPEND INITIAL LINE TO lt_simulation ASSIGNING FIELD-SYMBOL(<ls_simulation>).
        <ls_simulation>-matnr = <ls_items_to_check>-matnr.
        <ls_simulation>-werks = <ls_request>-werks.
        <ls_simulation>-current_status = <ls_items_to_check>-currentstatus.
        <ls_simulation>-target_status = <ls_items_to_check>-targetstatus.
        <ls_simulation>-simulation_id = <ls_items_to_check>-csrid.

        CALL FUNCTION 'ZPLM_CSR_PROCESS_ITEM' DESTINATION 'NONE'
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

        <ls_simulation>-local_created_by = <ls_request>-localcreatedby.
        <ls_simulation>-local_created_at = <ls_request>-localcreatedat.
        <ls_simulation>-local_last_changed_by = <ls_request>-locallastchangedby.
        <ls_simulation>-local_last_changed_at = <ls_request>-locallastchangedat.
        <ls_simulation>-last_changed_at = <ls_request>-lastchangedat.

      ENDLOOP."LOOP AT lt_items ASSIGNING FIELD-SYMBOL(<ls_items_to_check>).

    ENDLOOP."LOOP AT lt_requests ASSIGNING FIELD-SYMBOL(<ls_request>).

    "SGUTIER7 13:49:52 ----------} check rules and generate log entries



    "SGUTIER7 00:38:50 ----------{ reduction: concatenation of multiple row values into one string
    "select only possible after method "assess_item", where log is filled

*        "------RequireUncomment------------------------------------------------------------------------------------------------------------------------------
*    IF lt_simulation IS NOT INITIAL.
*    SELECT FROM zplm_r_csr_issues_data2
*    FIELDS csrid, matnr, ruletype, iconid
*    FOR ALL ENTRIES IN @lt_simulation
*    WHERE csrid = @lt_simulation-simulation_id
*    AND matnr = @lt_simulation-matnr
*    INTO TABLE @DATA(lt_rule_types).
*    ENDIF."IF lt_simulation IS NOT INITIAL.
*
*    SORT lt_rule_types BY csrid matnr ruletype.
*    LOOP AT lt_simulation ASSIGNING <ls_simulation>.
*    LOOP AT lt_rule_types ASSIGNING FIELD-SYMBOL(<ls_rule_types>) WHERE csrid = <ls_simulation>-simulation_id AND matnr = <ls_simulation>-matnr.
*    IF <ls_simulation>-issues IS INITIAL.
*    <ls_simulation>-issues = <ls_rule_types>-iconid.
*    ELSE.
*    <ls_simulation>-issues = <ls_simulation>-issues && ',' && <ls_rule_types>-iconid.
*    ENDIF.
*    ENDLOOP."LOOP AT lt_rule_types ASSIGNING FIELD-SYMBOL(<ls_rule_types>) WHERE csrid = <ls_simulation>-simulation_id AND matnr = <ls_simulation>-matnr.
*    ENDLOOP."LOOP AT lt_simulation ASSIGNING <ls_simulation>.
*    "SGUTIER7 00:38:50 ----------} reduction: concatenation of multiple row values into one string
*
*
*    "SGUTIER7 00:38:50 ----------{ reduction: concatenation of multiple row values into one string for header
*    "select only possible after method "assess_item", where log is filled
*    IF lt_csrequests_o IS NOT INITIAL AND lt_simulation IS NOT INITIAL.
*    SELECT FROM zplm_r_csr_issues_h_data2
*    FIELDS csrid, ruletype, iconid
*    FOR ALL ENTRIES IN @lt_csrequests_o
*    WHERE csrid = @lt_csrequests_o-id
*    INTO TABLE @DATA(lt_rule_types_h).
*    ENDIF."IF lt_requests IS NOT INITIAL.
*
*    SORT lt_rule_types_h BY csrid ruletype.
*    LOOP AT lt_csrequests_o ASSIGNING FIELD-SYMBOL(<ls_requests>).
*    CLEAR <ls_requests>-issues.
*    LOOP AT lt_rule_types_h ASSIGNING FIELD-SYMBOL(<ls_rule_types_h>) WHERE csrid = <ls_requests>-id.
*    IF <ls_requests>-issues IS INITIAL.
*    <ls_requests>-issues = <ls_rule_types_h>-iconid.
*    ELSE.
*    <ls_requests>-issues = <ls_requests>-issues && ',' && <ls_rule_types_h>-iconid.
*    ENDIF.
*    ENDLOOP."LOOP AT lt_rule_types_h ASSIGNING FIELD-SYMBOL(<ls_rule_types_h>) WHERE csrid = <ls_requests>-id.
*    ENDLOOP."LOOP AT lt_requests ASSIGNING FIELD-SYMBOL(<ls_requests>).
*    "SGUTIER7 00:38:50 ----------} reduction: concatenation of multiple row values into one string for header
*
*
*
*
*    "SGUTIER7 01:54:12 ----------{ update header entities with "issues" field
*    "prepare update table
*    DATA lt_csr_for_update_issues TYPE TABLE FOR UPDATE zcjs_i_csr_head.
*    LOOP AT lt_csrequests_o ASSIGNING <ls_requests>.
*    APPEND VALUE #( %tky = <ls_requests>-%tky
*    issues = <ls_requests>-issues
*    ) TO lt_csr_for_update_issues.
*    ENDLOOP.
*
*
*    " update data with issues
*    MODIFY ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
*    ENTITY csrequest
*    UPDATE FIELDS ( issues )
*    WITH lt_csr_for_update_issues.
*    "SGUTIER7 01:54:12 ----------} update header entities with "issues" field
*        "------RequireUncomment------------------------------------------------------------------------------------------------------------------------------


    "SGUTIER7 17:29:08 ----------{ update request item status according to individual result
    "prepare update table
    DATA lt_csr_i_for_update_status TYPE TABLE FOR UPDATE zcjs_i_csr_item.
    DATA: ls_simulation TYPE zdjs_csr_sim.
    LOOP AT lt_csrequests_o ASSIGNING <ls_request>.
      LOOP AT lt_items ASSIGNING <ls_items_to_check> WHERE csrid = <ls_request>-id
      " AND ( csristatus = gc_csr_i_status-approved OR csristatus = gc_csr_i_status-retry ).
      AND ( csristatus = gc_csr_i_status-approved ).


        ls_simulation = VALUE #( lt_simulation[
        simulation_id = <ls_request>-id
        werks = <ls_request>-werks
        matnr = <ls_items_to_check>-matnr ] OPTIONAL ).


        DATA: lv_request_item_status TYPE c LENGTH 2.
        CASE ls_simulation-sim_result.
          WHEN c_suggest-yes.
            lv_request_item_status = gc_csr_i_status-updated.
          WHEN c_suggest-no.
            lv_request_item_status = gc_csr_i_status-error.
        ENDCASE.
        APPEND VALUE #( %tky = <ls_items_to_check>-%tky
        csristatus = lv_request_item_status
        ) TO lt_csr_i_for_update_status.
      ENDLOOP."LOOP AT lt_items ASSIGNING <ls_items_to_check> WHERE csrid = <ls_request>-id
    ENDLOOP."LOOP AT lt_csrequests_o ASSIGNING <ls_request>.


    " update data with request item status
    MODIFY ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csr_item
    UPDATE FIELDS ( csristatus )
    WITH lt_csr_i_for_update_status.
    "SGUTIER7 17:29:08 ----------} update request item status according to individual result


    "SGUTIER7 18:46:57 ----------{ clear simulation result since target status should be empty now
    LOOP AT lt_simulation ASSIGNING <ls_simulation>.
      CLEAR:
      <ls_simulation>-target_status,
      <ls_simulation>-sim_result .
    ENDLOOP."LOOP AT lt_simulation ASSIGNING <ls_simulation>.

    "SGUTIER7 18:46:57 ----------} clear simulation result since target status should be empty now



    "SGUTIER7 03:34:04 ----------{ save cockpit simulation entries
    IF lt_simulation IS NOT INITIAL.
      MODIFY zdjs_csr_sim FROM TABLE @lt_simulation.
      IF sy-subrc IS NOT INITIAL.
        MESSAGE i251(zjs_msg_gap33) INTO DATA(lv_msg). ""Program error: DB operation failed.
        APPEND VALUE #(
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
        ) TO reported-csrequest.
      ENDIF."IF sy-subrc EQ 0."INSERT zplm_a_csr_head FROM TABLE lt_csr_head.
    ENDIF."IF lt_simulation IS NOT INITIAL.
    "SGUTIER7 03:34:04 ----------} save cockpit simulation entries



    " "SGUTIER7 17:53:11 ----------{ prepare update table for header status
    " LOOP AT lt_csrequests_o ASSIGNING FIELD-SYMBOL(<ls_csrequest_o>).
    " APPEND VALUE #( %tky = <ls_csrequest_o>-%tky
    " csrhstatus = gc_csr_h_status_closed
    "" modeindicator = lv_mode_indicator
    " modeindicator = gc_mode-online
    " ) TO lt_csr_for_update.
    " ENDLOOP.
    " "SGUTIER7 17:53:11 ----------} prepare update table for header status

    "SGUTIER7 16:49:34 ----------} WHEN gc_mode-online.


    "SGUTIER7 10:30:48 ----------} process approved entries online


    "
    " WHEN gc_mode-background.
    "
    "SGUTIER7 16:49:04 ----------{ WHEN gc_mode-background.




    "SGUTIER7 21:38:47 ----------{ read relevant CSR instance data (up-to date)
    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    "ENTITY csrequest FIELDS ( id csrnr werks ) WITH CORRESPONDING #( keys )
    ENTITY csrequest ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT lt_csrequests_o
    ENTITY csrequest BY \_item FIELDS ( csrid matnr currentstatus targetstatus csristatus ) WITH CORRESPONDING #( keys )
    RESULT lt_items.
    "SGUTIER7 21:38:47 ----------} read relevant CSR instance data (up-to date)




    "SGUTIER7 10:40:30 ----------{ process "Hold PO"/"Retry" entries in background

    "SGUTIER7 17:53:11 ----------{ prepare update table
    LOOP AT lt_csrequests_o ASSIGNING <ls_request>.
      " IF line_exists( lt_items[ csrid = <ls_request>-id csristatus = gc_csr_i_status-approved ] )
      " OR line_exists( lt_items[ csrid = <ls_request>-id csristatus = gc_csr_i_status-retry ] ).
      IF line_exists( lt_items[ csrid = <ls_request>-id csristatus = gc_csr_i_status-retry ] ).
        DATA(lv_csr_h_status) = gc_csr_h_status_hold_po.
      ELSE.


        "close it
        IF NOT ( line_exists( lt_items[ csrid = <ls_request>-id csristatus = gc_csr_i_status-approved ] )
        OR line_exists( lt_items[ csrid = <ls_request>-id csristatus = gc_csr_i_status-open ] )
        OR line_exists( lt_items[ csrid = <ls_request>-id csristatus = gc_csr_i_status-open_u ] )
        OR line_exists( lt_items[ csrid = <ls_request>-id csristatus = gc_csr_i_status-retry ] )
        OR line_exists( lt_items[ csrid = <ls_request>-id csristatus = gc_csr_i_status-in_process ] ) ).

          lv_csr_h_status = gc_csr_h_status_closed.



        ELSE."leave it open


          IF line_exists( lt_items[ csrid = <ls_request>-id csristatus = gc_csr_i_status-retry ] ).

            lv_csr_h_status = gc_csr_h_status_hold_po. "Hold PO at header level

          ELSE."IF line_exists( lt_items[ csrid = <ls_request>-id csristatus = gc_csr_i_status-retry ] ).
            IF <ls_request>-assignee IS INITIAL.
              lv_csr_h_status = gc_csr_h_status_open.
            ELSE.
              lv_csr_h_status = gc_csr_h_status_assig.
            ENDIF.
          ENDIF."IF line_exists( lt_items[ csrid = <ls_request>-id csristatus = gc_csr_i_status-retry ] ).



        ENDIF."leave it open


      ENDIF.


      DELETE lt_csr_for_update WHERE %tky = <ls_request>-%tky.

      APPEND VALUE #( %tky = <ls_request>-%tky
      csrhstatus = lv_csr_h_status
      modeindicator = gc_mode-background
      ) TO lt_csr_for_update.





      IF lv_csr_h_status = gc_csr_h_status_hold_po.

        "SGUTIER7 05:08:21 ----------{ send PO notification
        DATA(lt_keys_to_switch2) = keys.

        " read relevant CSR instance data (only CSR status + number + plant)
        READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
        ENTITY csrequest
        FIELDS ( csrhstatus csrnr werks id )
        WITH CORRESPONDING #( lt_keys_to_switch2 )
        RESULT DATA(lt_csrequests2).

        LOOP AT lt_csrequests2 ASSIGNING FIELD-SYMBOL(<ls_csrequest2>).

          DATA lt_recipients2 TYPE zjs_tt_gpp_html_lines.
          SELECT DISTINCT useremail FROM zcjs_r_csr_email_data
          WHERE werks = @<ls_csrequest2>-werks
          AND userprofile = @gc_purchasing_team
          INTO TABLE @lt_recipients2.  "#EC CI_SEL_NESTED "#EC CI_SUBRC

          IF lines( lt_recipients2 ) = 0.

            MESSAGE i226(zjs_msg_gap33) WITH <ls_csrequest2>-werks INTO lv_msg. "No Purch. Team recipients found for plant &1.
            APPEND VALUE #(
            %key = <ls_csrequest2>-%key
            %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
            ) TO reported-csrequest.
            CONTINUE.
          ENDIF.



          " "SGUTIER7 01:18:08 ----------{ send notification
          " "make sure update comes first and then notification

          CONSTANTS:
            lc_pur_notification       TYPE c LENGTH 1 VALUE 'P',
            lc_notification_generated TYPE c LENGTH 2 VALUE 'G',
            lc_recipient_to           TYPE c LENGTH 1 VALUE '1'.
          DATA ls_notif TYPE zdjs_csr_notif.
          DATA lt_notif_recipients TYPE STANDARD TABLE OF zdjs_csr_not_i.

          GET TIME STAMP FIELD DATA(lv_timestamp).
          ls_notif-id = <ls_csrequest2>-id.
          ls_notif-notiftype = lc_pur_notification.
          ls_notif-status = lc_notification_generated.
          ls_notif-local_created_by = sy-uname.
          ls_notif-local_created_at = lv_timestamp.
          ls_notif-local_last_changed_by = sy-uname.
          ls_notif-local_last_changed_at = lv_timestamp.
          ls_notif-last_changed_at = lv_timestamp.

          lt_notif_recipients = VALUE #( FOR <ls_rec>
          IN lt_recipients2
          INDEX INTO lv_index
          ( id = <ls_csrequest2>-id
          notiftype = lc_pur_notification
          recipienttype = lc_recipient_to
          log_item = CONV zjs_de_item( lv_index )
          recipientaddr = <ls_rec>
          local_created_by = sy-uname
          local_created_at = lv_timestamp
          local_last_changed_by = sy-uname
          local_last_changed_at = lv_timestamp
          last_changed_at = lv_timestamp
          )
          ).
          DELETE FROM zdjs_csr_not_i WHERE id = @<ls_csrequest2>-id AND notiftype = @lc_pur_notification.
          DELETE FROM zdjs_csr_notif WHERE id = @<ls_csrequest2>-id AND notiftype = @lc_pur_notification.
          INSERT zdjs_csr_notif FROM @ls_notif.
          INSERT zdjs_csr_not_i FROM TABLE @lt_notif_recipients.

          DATA(lv_aux2) = |{ <ls_csrequest2>-csrnr ALPHA = OUT }|.
          MESSAGE i269(zjs_msg_gap33) WITH lv_aux2 INTO lv_msg. "A notif. was gen. to Pur. Team for req. &1.
          APPEND VALUE #(
          %key = <ls_csrequest2>-%key
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success text = lv_msg )
          ) TO reported-csrequest.


          " "SGUTIER7 01:18:08 ----------} send notification


        ENDLOOP. "LOOP AT lt_csrequests ASSIGNING FIELD-SYMBOL(<ls_csrequest>).


        " read changed data for action result
        READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
        ENTITY csrequest
        ALL FIELDS WITH
        CORRESPONDING #( lt_csrequests2 )
        RESULT DATA(lt_csrequests_hldpo).

        " set action result
        result = VALUE #( FOR ls_csrequest IN lt_csrequests_hldpo ( %tky = ls_csrequest-%tky
        %param = ls_csrequest ) ).

      ENDIF. "IF lv_csr_h_status = gc_csr_h_status_hold_po.
      "SGUTIER7 05:08:21 ----------} send PO notification





    ENDLOOP.
    "SGUTIER7 17:53:11 ----------} prepare update table

    "SGUTIER7 16:49:04 ----------} WHEN gc_mode-background.

    "
    " ENDCASE."CASE lv_mode_indicator.
    "

    "SGUTIER7 10:40:30 ----------} process "Hold PO"/"Retry" entries in background





    "SGUTIER7 16:48:11 ----------{ final update and result
    " update data with header status
    MODIFY ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    UPDATE FIELDS ( csrhstatus modeindicator )
    WITH lt_csr_for_update.

    " read changed data for action result
    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest
    ALL FIELDS WITH
    CORRESPONDING #( lt_csrequests_o )
    RESULT DATA(lt_csrequests_finished).

    " set action result
    result = VALUE #( FOR ls_csrequest IN lt_csrequests_finished ( %tky = ls_csrequest-%tky
    %param = ls_csrequest ) ).
    "SGUTIER7 16:48:11 ----------} final update and result


    "SGUTIER7 03:49:24 ----------{ display log generated message

    LOOP AT lt_csrequests_o ASSIGNING <ls_request>.
      DATA(lv_aux) = |{ <ls_request>-csrnr ALPHA = OUT }|.
      MESSAGE i273(zjs_msg_gap33) WITH lv_aux INTO lv_msg. "Request &1 was processed.
      APPEND VALUE #(
      %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success text = lv_msg )
      ) TO reported-csrequest.
    ENDLOOP.


    MESSAGE i271(zjs_msg_gap33) INTO lv_msg. "Please go back to list page.
    APPEND VALUE #(
    %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information text = lv_msg )
    ) TO reported-csrequest.
    "SGUTIER7 03:49:24 ----------} display log generated message


  ENDMETHOD.



ENDCLASS.

CLASS lhc_CSR_Item DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    CONSTANTS:
      gc_csr_i_status_initial   TYPE c LENGTH 2 VALUE 'I1',
      gc_csr_i_status_failed    TYPE c LENGTH 2 VALUE 'I4',
      gc_csr_i_status_updated   TYPE c LENGTH 2 VALUE 'I3',
      gc_csr_i_status_inprocess TYPE c LENGTH 2 VALUE 'I2',

      gc_csr_h_status_draft     TYPE c LENGTH 2 VALUE 'H1',
      gc_csr_h_status_open      TYPE c LENGTH 2 VALUE 'H2',
      gc_csr_h_status_assig     TYPE c LENGTH 2 VALUE 'H3',
      gc_csr_h_status_hold_po   TYPE c LENGTH 2 VALUE 'H4',

      gc_init_internally        TYPE c LENGTH 1 VALUE 'I',
      gc_init_externally        TYPE c LENGTH 1 VALUE 'E',

      gc_master_data_team       TYPE zjs_de_csr_auth VALUE 'MDT',
      gc_external_user          TYPE zjs_de_csr_auth VALUE 'EXT',
      gc_asignee                TYPE zjs_de_csr_auth VALUE 'ASG',
      gc_support_admin          TYPE zjs_de_csr_auth VALUE 'ADM'.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR csr_item RESULT result.
    METHODS setcurrentstatus FOR DETERMINE ON MODIFY
      IMPORTING keys FOR csr_item~setcurrentstatus.



ENDCLASS.

CLASS lhc_CSR_Item IMPLEMENTATION.

  METHOD setcurrentstatus.

    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest FIELDS ( werks ) WITH CORRESPONDING #( keys MAPPING id = csrid )
    RESULT DATA(lt_csrequest_data)
    ENTITY csr_item FIELDS ( matnr ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_csr_item_data).

    "Mass processing not supported
    CHECK lines( lt_csrequest_data ) = 1 AND lines( lt_csr_item_data ) = 1.

    ASSIGN lt_csrequest_data[ 1 ] TO FIELD-SYMBOL(<ls_csrequest_data>).
    ASSIGN lt_csr_item_data[ 1 ] TO FIELD-SYMBOL(<ls_csr_item_data>).
    DATA: lv_current_status TYPE zjs_de_matstatus,
          lv_csr_i_status   TYPE c LENGTH 2.

    SELECT SINGLE FROM zcjs_i_csr_cpit2
    FIELDS matnr, werks, mmsta
    WHERE matnr = @<ls_csr_item_data>-matnr
    AND werks = @<ls_csrequest_data>-werks
    INTO @DATA(ls_item_result).        "#EC CI_SEL_NESTED "#EC CI_SUBRC
    IF sy-subrc EQ 0. "SELECT SINGLE mmsta
      lv_current_status = ls_item_result-mmsta.
      lv_csr_i_status = gc_csr_i_status_initial.
    ELSE.
      CLEAR lv_current_status.
      lv_csr_i_status = gc_csr_i_status_failed.
    ENDIF."IF sy-subrc EQ 0. "SELECT SINGLE mmsta



    IF lv_csr_i_status = gc_csr_i_status_failed.
      MESSAGE i298(zjs_msg_gap33) WITH |{ <ls_csr_item_data>-matnr }| |{ <ls_csrequest_data>-werks }| INTO DATA(lv_msg). "Error: Part &1 is not valid for plant &2.
      " APPEND VALUE #(
      " %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
      " ) TO reported-csrequest.
      <ls_csr_item_data>-csrcomments = lv_msg.
    ENDIF.


    MODIFY ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csr_item
    UPDATE SET FIELDS WITH VALUE #( FOR ls_item IN lt_csr_item_data
    ( %key = ls_item-%key
    %is_draft = ls_item-%is_draft
    currentstatus = lv_current_status
    csristatus = lv_csr_i_status
    csrcomments = <ls_csr_item_data>-csrcomments
    %control = VALUE #( currentstatus = if_abap_behv=>mk-on
    csristatus = if_abap_behv=>mk-on
    csrcomments = if_abap_behv=>mk-on )
    )
    ) REPORTED DATA(lt_modify_reported).

    reported = CORRESPONDING #( DEEP lt_modify_reported ).

    IF lv_csr_i_status = gc_csr_i_status_failed.
      " MESSAGE i298(zplm_gap33) WITH |{ <ls_csr_item_data>-matnr }| |{ <ls_csrequest_data>-werks }| INTO DATA(lv_msg). "Error: Part &1 is not valid for plant &2.
      APPEND VALUE #(
      %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
      ) TO reported-csrequest.
      " <ls_csr_item_data>-csrcomments = lv_msg.
    ENDIF.





  ENDMETHOD."METHOD SetCurrentStatus.

  METHOD get_instance_features.
    DATA: BEGIN OF ls_features,
            edit_targetstatus TYPE if_abap_behv=>t_xflag,
            edit_csristatus   TYPE if_abap_behv=>t_xflag,
          END OF ls_features.



    "SGUTIER7 21:38:47 ----------{ read relevant CSR instance data
    READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    ENTITY csrequest FIELDS ( id werks csrhstatus initindicator localcreatedby assignee ) WITH CORRESPONDING #( keys MAPPING id = csrid )
    RESULT DATA(lt_requests)
    ENTITY csr_item FIELDS ( csrid matnr csristatus ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_csr_item_data).
    CHECK lt_requests IS NOT INITIAL.
    "SGUTIER7 21:38:47 ----------} read relevant CSR instance data



    " READ ENTITIES OF zcjs_i_csr_head IN LOCAL MODE
    " ENTITY csrequest FIELDS ( werks ) WITH CORRESPONDING #( keys MAPPING id = csrid )
    " RESULT DATA(lt_csrequest_data)
    " ENTITY csr_item FIELDS ( matnr ) WITH CORRESPONDING #( keys )
    " RESULT DATA(lt_csr_item_data).


    "SGUTIER7 23:31:22 ----------{ get access profile for current user
    SELECT FROM zcjs_r_csr_visibility
    FIELDS werks, accessindicator
    FOR ALL ENTRIES IN @lt_requests
    WHERE werks = @lt_requests-werks
    INTO TABLE @DATA(lt_profiles).
    "SGUTIER7 23:31:22 ----------} get access profile for current user


    "SGUTIER7 23:51:37 ----------{ prepare criteria attributes at header level
    TYPES:
      BEGIN OF lty_s_req_criteria,
        csrid               TYPE sysuuid_x16,
        werks               TYPE werks_d,
        csrhstatus          TYPE c LENGTH 2,
        initindicator       TYPE c LENGTH 1,
        localcreatedby      TYPE abp_creation_user,
        assignee            TYPE usnam,
        is_master_data_team TYPE abap_bool,
        is_admin            TYPE abap_bool,
        is_external         TYPE abap_bool,
        is_assignee         TYPE abap_bool,
      END OF lty_s_req_criteria.
    DATA:
    lt_req_criteria TYPE STANDARD TABLE OF lty_s_req_criteria.

    lt_req_criteria = VALUE #( FOR ls_request IN lt_requests (
    csrid = ls_request-id
    werks = ls_request-werks
    csrhstatus = ls_request-csrhstatus
    initindicator = ls_request-initindicator
    localcreatedby = ls_request-localcreatedby
    assignee = ls_request-assignee
    is_master_data_team = COND #( WHEN line_exists( lt_profiles[ werks = ls_request-werks
    accessindicator = gc_master_data_team ]
    ) THEN abap_true ELSE abap_false )
    is_admin = COND #( WHEN line_exists( lt_profiles[ werks = ls_request-werks
    accessindicator = gc_support_admin ]
    ) THEN abap_true ELSE abap_false )
    is_assignee = COND #( WHEN line_exists( lt_profiles[ werks = ls_request-werks
    accessindicator = gc_asignee ]
    ) THEN abap_true ELSE abap_false )
    is_external = COND #( WHEN line_exists( lt_profiles[ werks = ls_request-werks
    accessindicator = gc_external_user ]
    ) THEN abap_true ELSE abap_false )
    ) ).
    "SGUTIER7 23:51:37 ----------} prepare criteria attributes at header level



    "SGUTIER7 00:19:44 ----------{ check criteria for feature control determination
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_keys>).


      "SGUTIER7 00:43:06 ----------{ edit logic for targetstatus
      IF
      "case a)
      lt_req_criteria[ csrid = <ls_keys>-csrid ]-csrhstatus = gc_csr_h_status_draft "status
      AND lt_req_criteria[ csrid = <ls_keys>-csrid ]-is_external = abap_true "profile
      AND lt_req_criteria[ csrid = <ls_keys>-csrid ]-initindicator = gc_init_externally "init mode
      AND lt_req_criteria[ csrid = <ls_keys>-csrid ]-localcreatedby = sy-uname "user

      OR

      "case b)
      lt_req_criteria[ csrid = <ls_keys>-csrid ]-csrhstatus = gc_csr_h_status_open "status
      AND ( lt_req_criteria[ csrid = <ls_keys>-csrid ]-is_master_data_team = abap_true OR "profile
      lt_req_criteria[ csrid = <ls_keys>-csrid ]-is_admin = abap_true )
      AND lt_req_criteria[ csrid = <ls_keys>-csrid ]-initindicator = gc_init_internally "init mode

      OR

      "case c)
      lt_req_criteria[ csrid = <ls_keys>-csrid ]-csrhstatus = gc_csr_h_status_assig "status
      AND ( lt_req_criteria[ csrid = <ls_keys>-csrid ]-is_master_data_team = abap_true OR "profile
      lt_req_criteria[ csrid = <ls_keys>-csrid ]-is_admin = abap_true )
      AND lt_req_criteria[ csrid = <ls_keys>-csrid ]-initindicator = gc_init_internally "init mode

      OR

      "case d)
      lt_req_criteria[ csrid = <ls_keys>-csrid ]-csrhstatus = gc_csr_h_status_assig "status
      AND lt_req_criteria[ csrid = <ls_keys>-csrid ]-is_assignee = abap_true "profile
      AND lt_req_criteria[ csrid = <ls_keys>-csrid ]-initindicator = gc_init_internally "init mode
      AND lt_req_criteria[ csrid = <ls_keys>-csrid ]-assignee = sy-uname "user
      .
        ls_features-edit_targetstatus = if_abap_behv=>fc-f-unrestricted.
      ELSE.
        ls_features-edit_targetstatus = if_abap_behv=>fc-f-read_only.
      ENDIF.
      "SGUTIER7 00:43:06 ----------} edit logic for targetstatus


      "SGUTIER7 00:43:34 ----------{ edit logic for csristatus
      IF
      "case a)
      lt_req_criteria[ csrid = <ls_keys>-csrid ]-csrhstatus = gc_csr_h_status_open "status
      AND ( lt_req_criteria[ csrid = <ls_keys>-csrid ]-is_master_data_team = abap_true OR "profile
      lt_req_criteria[ csrid = <ls_keys>-csrid ]-is_admin = abap_true )

      OR

      "case b)
      lt_req_criteria[ csrid = <ls_keys>-csrid ]-csrhstatus = gc_csr_h_status_assig "status
      AND ( lt_req_criteria[ csrid = <ls_keys>-csrid ]-is_master_data_team = abap_true OR "profile
      lt_req_criteria[ csrid = <ls_keys>-csrid ]-is_admin = abap_true )

      OR

      "case c)
      lt_req_criteria[ csrid = <ls_keys>-csrid ]-csrhstatus = gc_csr_h_status_assig "status
      AND lt_req_criteria[ csrid = <ls_keys>-csrid ]-is_assignee = abap_true "profile
      AND lt_req_criteria[ csrid = <ls_keys>-csrid ]-assignee = sy-uname "user

      OR

      "case d)
      lt_req_criteria[ csrid = <ls_keys>-csrid ]-csrhstatus = gc_csr_h_status_hold_po "status
      " AND lt_req_criteria[ csrid = <ls_keys>-csrid ]-is_admin = abap_true "profile
      AND ( lt_req_criteria[ csrid = <ls_keys>-csrid ]-is_master_data_team = abap_true OR "profile
      lt_req_criteria[ csrid = <ls_keys>-csrid ]-is_admin = abap_true )

      OR

      "case e)
      lt_req_criteria[ csrid = <ls_keys>-csrid ]-csrhstatus = gc_csr_h_status_hold_po "status
      AND lt_req_criteria[ csrid = <ls_keys>-csrid ]-is_assignee = abap_true "profile
      AND lt_req_criteria[ csrid = <ls_keys>-csrid ]-assignee = sy-uname "user
      .



        "SGUTIER7 04:12:58 ----------{ disable item status field when value is "Error"
        IF lt_csr_item_data[ %key = <ls_keys>-%key ]-csristatus = gc_csr_i_status_failed
        OR lt_csr_item_data[ %key = <ls_keys>-%key ]-csristatus = gc_csr_i_status_updated
        OR lt_csr_item_data[ %key = <ls_keys>-%key ]-csristatus = gc_csr_i_status_inprocess.

          ls_features-edit_csristatus = if_abap_behv=>fc-f-read_only.

        ELSE."IF lt_csr_item_data[ %key = <ls_keys>-%key ]-csristatus = gc_csr_i_status_failed.

          ls_features-edit_csristatus = if_abap_behv=>fc-f-unrestricted.

        ENDIF."IF lt_csr_item_data[ %key = <ls_keys>-%key ]-csristatus = gc_csr_i_status_failed.
        "SGUTIER7 04:12:58 ----------} disable item status field when value is "Error"


      ELSE.
        ls_features-edit_csristatus = if_abap_behv=>fc-f-read_only.
      ENDIF. "SGUTIER7 00:43:34 ----------} edit logic for csristatus


      "SGUTIER7 01:08:40 ----------{ include logic output as result
      INSERT VALUE #(
      %is_draft = <ls_keys>-%is_draft
      csrid = <ls_keys>-csrid
      matnr = <ls_keys>-matnr
      %field-targetstatus = ls_features-edit_targetstatus
      %field-csristatus = ls_features-edit_csristatus
      ) INTO TABLE result.
      "SGUTIER7 01:08:40 ----------} include logic output as result


    ENDLOOP."LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_keys>).

    "SGUTIER7 00:19:44 ----------} check criteria for feature control determination



  ENDMETHOD."METHOD get_instance_features.


ENDCLASS.
