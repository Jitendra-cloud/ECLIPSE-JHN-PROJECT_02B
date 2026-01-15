@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Block Indicator Value Help'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['BlockIndicator']
define view entity ZCJS_R_CSR_BL_IND_VH
  as select from ZCJS_R_DDCDS_CUST_DOM_VALUE_T(
p_domain_name:'FEDIA'
) as bl_indicator_vh
{
@UI.hidden: true
key value_position,

@UI.hidden: true
@Semantics.language: true
key language,
@UI.hidden: true
key cast( value_low as zjs_de_syrkt ) as BlockIndicator,

@EndUserText.label: 'Block Ind.'
@EndUserText.quickInfo: 'Blocking Indicator'
@Semantics.text: true
text as BlockIndicator_Text,

@UI.hidden: true
cast(
case $projection.BlockIndicator
when 'B' then '1' -- 'Error message' | 1: red colour
when 'A' then '2' -- 'Warning' | 2: yellow colour
else '0' -- 'No message' | 0: unknown
end
as zjs_de_grfn_criticality_color ) as BlockIndCriticality
}
