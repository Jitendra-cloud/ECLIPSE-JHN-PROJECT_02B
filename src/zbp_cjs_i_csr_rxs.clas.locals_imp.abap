CLASS lhc_CSR_Rule_Scenario DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR CSR_Rule_Scenario RESULT result.

ENDCLASS.

CLASS lhc_CSR_Rule_Scenario IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

ENDCLASS.
