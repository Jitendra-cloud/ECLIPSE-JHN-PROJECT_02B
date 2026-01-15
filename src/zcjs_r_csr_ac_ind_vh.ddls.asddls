@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Initiator Indicator Value Help'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['AccessIndicator']
define view entity ZCJS_R_CSR_AC_IND_VH
  as select from ZCJS_R_DDCDS_CUST_DOM_VALUE_T(
                 p_domain_name:'ZPLM_DO_CSR_AUTH'
                 ) as ac_indicator_vh
{
      @UI.hidden: true
  key value_position,
      @UI.hidden: true
      @Semantics.language: true
  key language,
  key cast( value_low as zjs_de_csr_auth )                              as AccessIndicator,
      @EndUserText.label: 'Acc. Ind.'
      @EndUserText.quickInfo: 'Access Indicator'
      @Semantics.text: true
      text                                                               as AccessIndicator_Text,
      @UI.hidden: true
      concat_with_space( value_low, concat_with_space('-', text, 1) , 1) as Description
}
