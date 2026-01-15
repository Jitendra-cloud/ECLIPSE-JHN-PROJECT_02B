CLASS lhc_CSR_Rule DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR CSR_Rule RESULT result.

    METHODS deleteRules FOR DETERMINE ON SAVE
      IMPORTING keys FOR CSR_Rule~deleteRules.

    METHODS generateRules FOR DETERMINE ON SAVE
      IMPORTING keys FOR CSR_Rule~generateRules.

    METHODS genRuleid FOR DETERMINE ON SAVE
      IMPORTING keys FOR CSR_Rule~genRuleid.

ENDCLASS.

CLASS lhc_CSR_Rule IMPLEMENTATION.

  METHOD genruleid.

    READ ENTITIES OF zcjs_i_csr_rule IN LOCAL MODE
    ENTITY csr_rule
    FIELDS ( ruleid )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_rule_data).

    LOOP AT lt_rule_data ASSIGNING FIELD-SYMBOL(<ls_rule_data>) WHERE ruleid IS INITIAL.


      CONSTANTS: lc_nr_range_nr TYPE zjs_de_nrnr VALUE '01',
                 lc_object      TYPE zjs_de_nrobj VALUE 'ZPLM_CSR_R'.

      DO 1000 TIMES.                                    "#EC CI_NESTED.

        TRY.
            cl_numberrange_runtime=>number_get( EXPORTING nr_range_nr = lc_nr_range_nr "'01'
            object = lc_object "'ZPLM_CSR_R'
            IMPORTING number = DATA(lv_number)
            returncode = DATA(lv_rcode) ). "#EC CI_IMUD_NESTED "#EC CI_SEL_NESTED "#EC CI_SROFC_NESTED
          CATCH cx_root INTO DATA(lo_error).
            <ls_rule_data>-ruleid = '###'.
        ENDTRY.

        <ls_rule_data>-ruleid = lv_number+17.

        SELECT COUNT( * ) FROM zdjs_csr_rule
        WHERE rule_id EQ @<ls_rule_data>-ruleid
        INTO @DATA(lv_count).          "#EC CI_SEL_NESTED "#EC CI_SUBRC

        IF lv_count = 0.
          EXIT.
        ENDIF.

      ENDDO."DO 1000 TIMES.

      IF lv_count NE 0.
        MESSAGE i207(zjs_msg_gap33) INTO DATA(lv_msg). "Program error: up to 1000 rules are supported.
*        MESSAGE i207(zjs_msg_gap18_19) INTO DATA(lv_msg).
        APPEND VALUE #(
        %key-id = <ls_rule_data>-id
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success text = lv_msg )
        ) TO reported-csr_rule.
      ENDIF."IF lv_count NE 0.


      MODIFY ENTITIES OF zcjs_i_csr_rule IN LOCAL MODE
      ENTITY csr_rule
      UPDATE FIELDS ( ruleid )
      WITH VALUE #( ( %tky = <ls_rule_data>-%tky ruleid = <ls_rule_data>-ruleid %control-ruleid = if_abap_behv=>mk-on ) ).

    ENDLOOP.


  ENDMETHOD.

  METHOD deleterules.

    LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_keys>).

      DELETE FROM zdjs_csr_rxs
      WHERE ruleuuid = @<ls_keys>-id.  "#EC CI_IMUD_NESTED "#EC CI_SUBRC

    ENDLOOP."LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_keys>).

  ENDMETHOD.

  METHOD generaterules.

    DATA: lt_insert TYPE STANDARD TABLE OF zdjs_csr_rxs.

    SELECT FROM zdjs_csr_scen FIELDS
    current_status,
    target_status,
    local_created_by,
    local_created_at,
    local_last_changed_by,
    local_last_changed_at,
    last_changed_at
    INTO TABLE @DATA(lt_scenarios).       "#EC CI_SUBRC "#EC CI_NOWHERE

    LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_keys>).


      lt_insert = VALUE #( FOR ls_scenarios IN lt_scenarios ( VALUE #(

      current_status = ls_scenarios-current_status
      target_status = ls_scenarios-target_status
      ruleuuid = <ls_keys>-id
      local_created_by = ls_scenarios-local_created_by
      local_created_at = ls_scenarios-local_created_at
      local_last_changed_by = ls_scenarios-local_last_changed_by
      local_last_changed_at = ls_scenarios-local_last_changed_at
      last_changed_at = ls_scenarios-last_changed_at
      )
      ) ).
      INSERT zdjs_csr_rxs FROM TABLE @lt_insert. "#EC CI_IMUD_NESTED "#EC CI_SUBRC



    ENDLOOP."LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_keys>).
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.


ENDCLASS.
