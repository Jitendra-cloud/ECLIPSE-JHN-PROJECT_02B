@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR Header Status Value Help'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['csr_h_status']
define view entity ZCJS_R_CSR_STAT_H_VH
  as select from ZCJS_R_DDCDS_CUST_DOM_VALUE_T(
                 p_domain_name:'ZPLM_DO_CSR_STAT'
                 ) as csr_h_status_vh
{
      @UI.hidden: true
  key value_position,
      @UI.hidden: true
      @Semantics.language: true
  key language,
      @UI.textArrangement: #TEXT_ONLY
      @ObjectModel.text.element: [ 'csr_h_status_Text' ]
  key cast( value_low as abap.char( 2 ) )                                as csr_h_status,

      @UI.hidden: true
      @EndUserText.label: 'CSR H. Stat.'
      @EndUserText.quickInfo: 'CSR Header Status'
      @Consumption.valueHelpDefault.display: true
      @Semantics.text: true
      text                                                               as csr_h_status_Text,
      @UI.hidden: true
      concat_with_space( value_low, concat_with_space('-', text, 1) , 1) as Description
}
where
  value_low like 'H%'
