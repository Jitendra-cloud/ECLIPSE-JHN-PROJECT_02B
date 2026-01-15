@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Notif. Stat. Indicator Value Help'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['NotStIndicator']
define view entity ZCJS_R_CSR_NS_IND_VH
  as select from ZCJS_R_DDCDS_CUST_DOM_VALUE_T(
                 p_domain_name:'ZPLM_DO_CSR_NOTIF_STAT'
                 ) as ns_indicator_vh
{
      @UI.hidden: true
  key value_position,
      @UI.hidden: true
      @Semantics.language: true
  key language,
      @UI.hidden: true
  key cast( value_low as abap.char( 1 ) ) as NotStIndicator,
      @EndUserText.label: 'Notification Status'
      @EndUserText.quickInfo: 'Notification Status'
      @Semantics.text: true
      text                                as NotStIndicator_Text,
      @UI.hidden: true
      cast(
      case $projection.NotStIndicator
      when 'S' then '3' -- 'Success' | 3: green colour
      when 'E' then '1' -- 'Error message' | 1: red colour
      when 'B' then '2' -- 'Warning' | 2: yellow colour
      else '0' -- 'No message' | 0: unknown
      end
      as zjs_de_grfn_criticality_color )  as NotStIndCriticality,
      @UI.hidden: true
      cast(
      case $projection.NotStIndicator
      when 'G' then 'X'
      when 'S' then 'X'
      when 'E' then 'X'
      when 'B' then 'X'
      else ' '
      end
      as boole_d )                        as NotStIndVisibility
}
