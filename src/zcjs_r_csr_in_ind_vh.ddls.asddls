@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Initiator Indicator Value Help'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['InitIndicator']
define view entity ZCJS_R_CSR_IN_IND_VH
  as select from ZCJS_R_DDCDS_CUST_DOM_VALUE_T(
                 p_domain_name:'ZPLM_DO_INIT_IND'
                 ) as in_indicator_vh
{
      @UI.hidden: true
  key value_position,
      @UI.hidden: true
      @Semantics.language: true
  key language,
      @UI.textArrangement: #TEXT_ONLY
      @ObjectModel.text.element: [ 'InitIndicator_Text' ]
  key cast( value_low as abap.char( 1 ) ) as InitIndicator,
      @UI.hidden: true
      @EndUserText.label: 'Init. Ind.'
      @EndUserText.quickInfo: 'Initiator Indicator'
      @Consumption.valueHelpDefault.display: true
      @Semantics.text: true
      text                                as InitIndicator_Text
}
