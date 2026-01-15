@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR Item Status Value Help'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['csr_i_status']
define view entity ZCJS_R_CSR_STAT_I_VH
  as select from ZCJS_R_DDCDS_CUST_DOM_VALUE_T(
                 p_domain_name:'ZPLM_DO_CSR_STAT'
                 ) as csr_i_status_vh
{
      @UI.hidden: true
  key value_position,
      @UI.hidden: true
  key language,
      @UI.hidden: true
  key cast( value_low as abap.char( 2 ) )                              as csr_i_status,
      @EndUserText.label: 'CSR I. Stat.'
      @EndUserText.quickInfo: 'CSR Item Status'
      text                                                               as csr_i_status_Text,
      @UI.hidden: true
      concat_with_space( value_low, concat_with_space('-', text, 1) , 1) as Description
}
where
     value_low like 'I%'
  or value_low like 'U%'
