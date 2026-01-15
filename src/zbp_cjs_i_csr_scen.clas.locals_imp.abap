CLASS lhc_CSR_Scenario DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR CSR_Scenario RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR CSR_Scenario RESULT result.

    METHODS deleteRules FOR DETERMINE ON SAVE
      IMPORTING keys FOR CSR_Scenario~deleteRules.

    METHODS generateRules FOR DETERMINE ON SAVE
      IMPORTING keys FOR CSR_Scenario~generateRules.

ENDCLASS.

CLASS lhc_CSR_Scenario IMPLEMENTATION.







  "-----------------------------------------------------------------{ METHOD get_global_authorizations. }
  "
  METHOD get_global_authorizations.                         "#EC NEEDED
  ENDMETHOD."METHOD get_global_authorizations.





  "-----------------------------------------------------------------{ METHOD generaterules. }
  "
  METHOD generaterules.

    DATA: lt_insert TYPE STANDARD TABLE OF zdjs_csr_rxs.

    SELECT FROM zdjs_csr_rule FIELDS
    id,
    local_created_by,
    local_created_at,
    local_last_changed_by,
    local_last_changed_at,
    last_changed_at
    INTO TABLE @DATA(lt_rules).           "#EC CI_SUBRC "#EC CI_NOWHERE


    LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_keys>).


      lt_insert = VALUE #( FOR ls_rules IN lt_rules ( VALUE #(
      current_status = <ls_keys>-currentstatus
      target_status = <ls_keys>-targetstatus
      ruleuuid = ls_rules-id
      local_created_by = ls_rules-local_created_by
      local_created_at = ls_rules-local_created_at
      local_last_changed_by = ls_rules-local_last_changed_by
      local_last_changed_at = ls_rules-local_last_changed_at
      last_changed_at = ls_rules-last_changed_at
      )
      ) ).
      INSERT zdjs_csr_rxs FROM TABLE @lt_insert. "#EC CI_IMUD_NESTED "#EC CI_SUBRC


    ENDLOOP."LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_keys>).

  ENDMETHOD. "METHOD generaterules.






  "-----------------------------------------------------------------{ METHOD deleterules. }
  "
  METHOD deleterules.

    LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_keys>).

      DELETE FROM zdjs_csr_rxs
      WHERE current_status = @<ls_keys>-currentstatus
      AND target_status = @<ls_keys>-targetstatus. "#EC CI_IMUD_NESTED "#EC CI_SUBRC

    ENDLOOP."LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_keys>).

  ENDMETHOD. "METHOD deleterules.







  "-----------------------------------------------------------------{ METHOD get_instance_features. }
  "
  METHOD get_instance_features.



    "SGUTIER7 16:34:09 ----------{ get current entry
    READ ENTITIES OF zcjs_i_csr_scen IN LOCAL MODE
    ENTITY csr_scenario FIELDS ( currentstatus targetstatus automatic ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_conf_data).
    "SGUTIER7 16:34:09 ----------} get current entry





    "SGUTIER7 17:15:36 ----------{ get siblings with flag Automatic active
    CHECK lt_conf_data IS NOT INITIAL.
    SELECT FROM zcjs_i_csr_scen
    FIELDS currentstatus, targetstatus, automatic
    FOR ALL ENTRIES IN @lt_conf_data
    WHERE currentstatus = @lt_conf_data-currentstatus
    AND automatic = @abap_true
    INTO TABLE @DATA(lt_auto_siblings).
    "SGUTIER7 17:15:36 ----------} get siblings with flag Automatic active




    LOOP AT lt_conf_data ASSIGNING FIELD-SYMBOL(<ls_conf_data>).




      "SGUTIER7 17:00:10 ----------{ identify if there is any siblings with flag Automatic active
      DATA lv_auto_exists TYPE boole_d.
      lv_auto_exists = abap_false.
      lv_auto_exists = REDUCE #(
      INIT lv_a TYPE boole_d
      FOR ls_b IN lt_auto_siblings
      WHERE ( currentstatus = <ls_conf_data>-currentstatus
      AND targetstatus NE <ls_conf_data>-targetstatus )
      NEXT lv_a = abap_true
      ).
      "SGUTIER7 17:00:10 ----------} identify if there is any siblings with flag Automatic active



      IF <ls_conf_data>-%is_draft = if_abap_behv=>mk-on.

        IF lv_auto_exists = abap_true.

          INSERT VALUE #(
          %is_draft = <ls_conf_data>-%is_draft
          currentstatus = <ls_conf_data>-currentstatus
          targetstatus = <ls_conf_data>-targetstatus
          %field-automatic = if_abap_behv=>fc-f-read_only
          %field-timefrom = if_abap_behv=>fc-f-read_only
          %field-timeto = if_abap_behv=>fc-f-read_only
          ) INTO TABLE result.

        ELSE."IF lv_auto_exists = abap_true.

          INSERT VALUE #(
          %is_draft = <ls_conf_data>-%is_draft
          currentstatus = <ls_conf_data>-currentstatus
          targetstatus = <ls_conf_data>-targetstatus
          %field-automatic = if_abap_behv=>fc-f-unrestricted
          %field-timefrom = if_abap_behv=>fc-f-unrestricted
          %field-timeto = if_abap_behv=>fc-f-unrestricted
          ) INTO TABLE result.

        ENDIF."IF lv_auto_exists = abap_true.

      ELSE."IF <ls_conf_data>-%is_draft = if_abap_behv=>mk-on.

        INSERT VALUE #(
        %is_draft = <ls_conf_data>-%is_draft
        currentstatus = <ls_conf_data>-currentstatus
        targetstatus = <ls_conf_data>-targetstatus
        %field-automatic = if_abap_behv=>fc-f-read_only
        %field-timefrom = if_abap_behv=>fc-f-read_only
        %field-timeto = if_abap_behv=>fc-f-read_only
        ) INTO TABLE result.

      ENDIF."IF <ls_conf_data>-%is_draft = if_abap_behv=>mk-on.




    ENDLOOP."LOOP AT lt_conf_data ASSIGNING FIELD-SYMBOL(<ls_conf_data>).









  ENDMETHOD."METHOD get_instance_features.












ENDCLASS.
