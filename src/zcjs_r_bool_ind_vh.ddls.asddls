@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Initiator Indicator Value Help'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['BooleanIndicator']
define view entity ZCJS_R_BOOL_IND_VH
  as select from ZCJS_R_DDCDS_CUST_DOM_VALUE_T(

                 p_domain_name:'BOOLE'
                 ) as bool_indicator_vh
{
      @UI.hidden: true
  key value_position,

      @UI.hidden: true
      @Semantics.language: true
  key language,
      @UI.hidden: true
  key cast( value_low as boole_d )                                       as BooleanIndicator,


      @UI.hidden: true
      cast(
      case $projection.BooleanIndicator
      when 'X' then '1' --| 1: red colour
      else '0'
      end
      as zjs_de_grfn_criticality_color )                                 as CriticalityRed,

      @UI.hidden: true
      cast(
      case $projection.BooleanIndicator
      when 'X' then '2' --| 1: Yellow colour
      else '0'
      end
      as zjs_de_grfn_criticality_color )                                 as CriticalityYellow,

      @UI.hidden: true
      cast(
      case $projection.BooleanIndicator
      when 'X' then '3' --| 1: Green colour
      else '0'
      end
      as zjs_de_grfn_criticality_color )                                 as CriticalityGreen,



      @UI.hidden: true
      @EndUserText.label: 'Boolean Ind.'
      @EndUserText.quickInfo: 'Boolean Indicator'
      @Semantics.text: true
      text                                                               as BooleanIndicator_Text,
      concat_with_space( value_low, concat_with_space('-', text, 1) , 1) as Description
}
