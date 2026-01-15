@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Mode Indicator Value Help'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['ModeIndicator']
define view entity ZCJS_R_CSR_EX_IND_VH
  as select from ZCJS_R_DDCDS_CUST_DOM_VALUE_T(
                 p_domain_name:'ZPLM_DO_EXEC_IND'
                 ) as in_indicator_vh
{
      @UI.hidden: true
  key value_position,

      @UI.hidden: true
      @Semantics.language: true
  key language,
      @UI.textArrangement: #TEXT_ONLY
      @ObjectModel.text.element: [ 'ModeIndicator_Text' ]
  key cast( value_low as abap.char( 1 ) )                                as ModeIndicator,

      @UI.hidden: true
      @EndUserText.label: 'Mode Ind.'
      @EndUserText.quickInfo: 'Mode Indicator'
      @Consumption.valueHelpDefault.display: true
      @Semantics.text: true
      text                                                               as ModeIndicator_Text,
      @UI.hidden: true
      concat_with_space( value_low, concat_with_space('-', text, 1) , 1) as Description
}
