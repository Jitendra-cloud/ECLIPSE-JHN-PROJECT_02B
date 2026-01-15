CLASS lhc_CSR_Parameters DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR CSR_Parameters RESULT result.

    METHODS Synchronize FOR MODIFY
      IMPORTING keys FOR ACTION CSR_Parameters~Synchronize.

    METHODS Generate_Item_Number FOR DETERMINE ON SAVE
      IMPORTING keys FOR CSR_Parameters~Generate_Item_Number.

ENDCLASS.

CLASS lhc_CSR_Parameters IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD Synchronize.
    CONSTANTS:
      lc_proc_area TYPE c LENGTH 3 VALUE 'PLM',
      lc_dev_id    TYPE c LENGTH 20 VALUE 'GAP33'.

    SELECT * FROM zdjs_csr_param INTO TABLE @DATA(lt_existent_params).

    IF lt_existent_params IS INITIAL.



      "SGUTIER7 01:37:34 ----------{ get parameters from source table
      SELECT * FROM zdjs_ta_params
      WHERE proc_area = @lc_proc_area
      AND dev_id = @lc_dev_id
      INTO TABLE @DATA(lt_global_params).

      "SGUTIER7 01:37:34 ----------} get parameters from source table




      "SGUTIER7 01:37:59 ----------{ fix parameters from source table
      LOOP AT lt_global_params ASSIGNING FIELD-SYMBOL(<ls_ca_params>).
        IF <ls_ca_params>-changed_on IS INITIAL.
          <ls_ca_params>-changed_on = sy-datum.
        ENDIF."IF <ls_ca_params>-changed_on IS INITIAL.
        IF <ls_ca_params>-changed_by IS INITIAL.
          <ls_ca_params>-changed_by = sy-uname.
        ENDIF."IF <ls_ca_params>-changed_on IS INITIAL.
      ENDLOOP."LOOP AT lt_ca_params ASSIGNING FIELD-SYMBOL(<ls_ca_params>).
      "SGUTIER7 01:37:59 ----------} fix parameters from source table





      "SGUTIER7 01:38:21 ----------{ prepare entries for app table
      TRY.
          lt_existent_params = VALUE #(
          FOR ls_ca_params IN lt_global_params (
          id = cl_system_uuid=>create_uuid_x16_static( )
          identifier = ls_ca_params-identifier
          item = ls_ca_params-item
          sign = ls_ca_params-sign
          opti = ls_ca_params-opti
          parameter1 = ls_ca_params-parameter1
          parameter2 = ls_ca_params-parameter2
          parameter3 = ls_ca_params-parameter3
          parameter4 = ls_ca_params-parameter4
          parameter5 = ls_ca_params-parameter5
          identifier_desc = ls_ca_params-identifier_desc
          parameter_desc = ls_ca_params-parameter_desc
          active = ls_ca_params-active

          local_created_by = ls_ca_params-changed_by
          local_last_changed_by = ls_ca_params-changed_by
          local_created_at = xco_cp_time=>moment( iv_year = ls_ca_params-changed_on(4)
          iv_month = ls_ca_params-changed_on+4(2)
          iv_day = ls_ca_params-changed_on+6(2)
          iv_hour = '00'
          iv_minute = '00'
          iv_second = '00'
          )->as( xco_cp_time=>format->abap )->value


          local_last_changed_at = xco_cp_time=>moment( iv_year = ls_ca_params-changed_on(4)
          iv_month = ls_ca_params-changed_on+4(2)
          iv_day = ls_ca_params-changed_on+6(2)
          iv_hour = '00'
          iv_minute = '00'
          iv_second = '00'
          )->as( xco_cp_time=>format->abap )->value

          last_changed_at = xco_cp_time=>moment( iv_year = ls_ca_params-changed_on(4)
          iv_month = ls_ca_params-changed_on+4(2)
          iv_day = ls_ca_params-changed_on+6(2)
          iv_hour = '00'
          iv_minute = '00'
          iv_second = '00'
          )->as( xco_cp_time=>format->abap )->value

          ) ).
        CATCH cx_uuid_error .
          CLEAR lt_existent_params.
      ENDTRY.
      "SGUTIER7 01:38:21 ----------} prepare entries for app table


      IF lt_existent_params IS INITIAL.
        MESSAGE i285(zjs_msg_gap33) INTO DATA(lv_msg). "Parameters synchronized.
        APPEND VALUE #(
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success text = lv_msg )
        ) TO reported-csr_parameters.
        EXIT.
      ENDIF.


      "SGUTIER7 01:40:16 ----------{ Initialization: insert entries in empty table
      INSERT zdjs_csr_param FROM TABLE @lt_existent_params.
      DATA(lv_result) = sy-subrc.
      "SGUTIER7 01:40:16 ----------} Initialization: insert entries in empty table



      "SGUTIER7 01:41:09 ----------{ display message depending on result
      IF lv_result IS INITIAL.
        MESSAGE i285(zjs_msg_gap33) INTO lv_msg. "Parameters synchronized.
        APPEND VALUE #(
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success text = lv_msg )
        ) TO reported-csr_parameters.
      ELSE."IF lv_result IS INITIAL.
        MESSAGE i286(zjs_msg_gap33) INTO lv_msg. "Synchronization error. Try again later.
        APPEND VALUE #(
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
        ) TO reported-csr_parameters.
      ENDIF."IF lv_result IS INITIAL.
      "SGUTIER7 01:41:09 ----------} display message depending on result




    ELSE."IF lt_existent_params IS INITIAL.




      "SGUTIER7 06:36:51 ----------{ Initialization: delete previous entries from global table
      DELETE FROM zdjs_ta_params
      WHERE proc_area = @lc_proc_area
      AND dev_id = @lc_dev_id.
      lv_result = sy-subrc.
      "SGUTIER7 06:36:51 ----------} Initialization: delete previous entries from global table



      "SGUTIER7 01:41:09 ----------{ display message depending on result
      IF lv_result IS NOT INITIAL.
        MESSAGE i286(zjs_msg_gap33) INTO lv_msg. "Synchronization error. Try again later.
        APPEND VALUE #(
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
        ) TO reported-csr_parameters.
        EXIT.
      ENDIF."IF lv_result IS NOT INITIAL.
      "SGUTIER7 01:41:09 ----------} display message depending on result



      "SGUTIER7 01:38:21 ----------{ prepare entries for global table
      DATA: lt_global_params_to_insert TYPE STANDARD TABLE OF zdjs_ta_params.



      lt_global_params_to_insert = VALUE #(
      FOR ls_existent_params IN lt_existent_params (
      proc_area = lc_proc_area
      dev_id = lc_dev_id
      identifier = ls_existent_params-identifier
      item = ls_existent_params-item
      sign = ls_existent_params-sign
      opti = ls_existent_params-opti
      parameter1 = ls_existent_params-parameter1
      parameter2 = ls_existent_params-parameter2
      parameter3 = ls_existent_params-parameter3
      parameter4 = ls_existent_params-parameter4
      parameter5 = ls_existent_params-parameter5
      identifier_desc = ls_existent_params-identifier_desc
      parameter_desc = ls_existent_params-parameter_desc
      active = ls_existent_params-active
      changed_by = ls_existent_params-local_last_changed_by
      changed_on = sy-datum
      ) ).
      "SGUTIER7 01:38:21 ----------} prepare entries for global table


      "SGUTIER7 06:42:49 ----------{ Synchronization: copy entries from App to global table
      INSERT zdjs_ta_params FROM TABLE @lt_global_params_to_insert.
      lv_result = sy-subrc.
      "SGUTIER7 06:42:49 ----------} Synchronization: copy entries from App to global table



      "SGUTIER7 01:41:09 ----------{ display message depending on result
      IF lv_result IS INITIAL.
        MESSAGE i285(zjs_msg_gap33) INTO lv_msg. "Parameters synchronized.
        APPEND VALUE #(
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success text = lv_msg )
        ) TO reported-csr_parameters.
      ELSE."IF lv_result IS INITIAL.
        MESSAGE i286(zjs_msg_gap33) INTO lv_msg. "Synchronization error. Try again later.
        APPEND VALUE #(
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
        ) TO reported-csr_parameters.
      ENDIF."IF lv_result IS INITIAL.
      "SGUTIER7 01:41:09 ----------} display message depending on result

    ENDIF."IF lt_existent_params IS INITIAL.

  ENDMETHOD.

  METHOD Generate_Item_Number.

    READ ENTITIES OF zcjs_i_csr_param IN LOCAL MODE
      ENTITY csr_parameters
      FIELDS ( identifier item )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_parameters_to_assign).

    SELECT * FROM zdjs_csr_param INTO TABLE @DATA(lt_existent_params).

    DATA lv_item TYPE n LENGTH 3.

    LOOP AT lt_parameters_to_assign ASSIGNING FIELD-SYMBOL(<ls_parameters_to_assign>) WHERE item IS INITIAL.

      lv_item = 1.

      DO 1000 TIMES.                                    "#EC CI_NESTED.
        IF NOT ( line_exists( lt_existent_params[ identifier = <ls_parameters_to_assign>-identifier item = lv_item ] ) ).
          <ls_parameters_to_assign>-item = lv_item.
          APPEND VALUE #( identifier = <ls_parameters_to_assign>-identifier
                          item       = <ls_parameters_to_assign>-item ) TO lt_existent_params.
          EXIT.
        ENDIF."IF NOT ( line_exists( lt_existent_params[ identifier = <ls_parameters_to_assign>-identifier item = lv_item ] ) ).
        lv_item += 1.
      ENDDO."DO 1000 TIMES.

      IF <ls_parameters_to_assign>-item IS INITIAL.
        MESSAGE i287(zjs_msg_gap33) INTO DATA(lv_msg). "Program error: up to 1000 entries are supported.
        APPEND VALUE #(
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg )
        ) TO reported-csr_parameters.
        DELETE lt_parameters_to_assign.
      ENDIF."IF <ls_parameters_to_assign>-item IS INITIAL.

    ENDLOOP."LOOP AT lt_parameters_to_assign ASSIGNING FIELD-SYMBOL(<ls_parameters_to_assign>) WHERE item IS INITIAL.


    MODIFY ENTITIES OF zcjs_i_csr_param IN LOCAL MODE
    ENTITY csr_parameters
    UPDATE FIELDS ( item )
    WITH VALUE #( FOR ls_parameters_to_assign IN lt_parameters_to_assign WHERE ( item IS NOT INITIAL ) ( %tky = ls_parameters_to_assign-%tky
                                                                                                         item = ls_parameters_to_assign-item
                                                                                                         %control-item = if_abap_behv=>mk-on ) ).




  ENDMETHOD.

ENDCLASS.
