@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR Message Type Value Help'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['csr_msgty']
define view entity ZCJS_R_CSR_MSGTY2_VH
  as select from ZCJS_R_DDCDS_CUST_DOM_VALUE_T(
                 // p_domain_name:'MSGTY_CO'
                 p_domain_name:'ZPLM_DO_CSR_MSGTY_CO'

                 ) as csr_msgty_vh
{
      @UI.hidden: true
  key value_position,
      @UI.hidden: true
      @Semantics.language: true
  key language,
      @ObjectModel.text.element: [ 'csr_msgty_Text' ]
      @UI.textArrangement: #TEXT_ONLY
  key cast( value_low as zjs_de_msgty_co )                                      as csr_msgty,
      @EndUserText.label: 'Msg. Type'
      @EndUserText.quickInfo: 'Msg. Type'
      text                                                               as csr_msgty_Text,
      @UI.hidden: true
      concat_with_space( value_low, concat_with_space('-', text, 1) , 1) as Description,
      @UI.hidden: true
      case $projection.csr_msgty
      when 'S' then 3 -- 'Success' | 3: green colour
      when 'E' then 1 -- 'Error' | 1: red colour
      when 'W' then 2 -- 'Warning' | 2: Yellow colour
      else 0 -- 'nothing' | 0: unknown
      end                                                                as MsgCriticality,
      @UI.hidden: true
      case $projection.csr_msgty
      when 'S' then 'X' -- 'Success' | 'X': simple
      when 'E' then 'X' -- 'Error' | 'X': simple
      else ' ' -- 'nothing' | ' ': additional
      end                                                                as MsgSimplicity

}
