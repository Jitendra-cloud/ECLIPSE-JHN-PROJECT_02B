CLASS zcl_js_ca_params DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    METHODS constructor
      IMPORTING
        VALUE(im_proc_area)  TYPE zjs_de_proc_area
        VALUE(im_dev_id)     TYPE zjs_de_dev_id
        VALUE(im_identifier) TYPE zjs_de_identifier OPTIONAL
      RAISING
        zcx_ca_exceptions.

    METHODS get_param
      RETURNING
        VALUE(re_t_param) TYPE zjs_tt_params.

    METHODS check_validity
      RETURNING VALUE(re_active) TYPE boolean.

  PROTECTED SECTION.
  PRIVATE SECTION.

    TYPES:
        gty_params TYPE TABLE OF zdjs_ta_params.

    DATA gv_proc_area TYPE zjs_de_proc_area.
    DATA gv_dev_id TYPE zjs_de_dev_id.
    DATA gv_identifier TYPE zjs_de_identifier.
    DATA gt_params TYPE gty_params.

ENDCLASS.



CLASS ZCL_JS_CA_PARAMS IMPLEMENTATION.


  METHOD check_validity.

  ENDMETHOD.


  METHOD constructor.

  ENDMETHOD.


  METHOD get_param.

  ENDMETHOD.
ENDCLASS.
