CLASS lhc_CSR_NotifRecipient DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR CSR_NotifRecipient RESULT result.

ENDCLASS.

CLASS lhc_CSR_NotifRecipient IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

ENDCLASS.
