@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Notif. Recip. Ty. Indicator Value Help'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['NotRTIndicator']
define view entity ZCJS_R_CSR_NR_IND_VH
  as select from ZCJS_R_DDCDS_CUST_DOM_VALUE_T(
                 p_domain_name:'ZPLM_DO_CSR_NOTIF_RCTY'
                 ) as nr_indicator_vh
{
      @UI.hidden: true
  key value_position,
      @UI.hidden: true
      @Semantics.language: true
  key language,
      @UI.hidden: true
  key cast( value_low as abap.char( 1 ) ) as NotRTIndicator,
      @EndUserText.label: 'Notification Rec.Ty.'
      @EndUserText.quickInfo: 'Notification Recipient Type'
      @Semantics.text: true
      text                                as NotRTIndicator_Text
}
