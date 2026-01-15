@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Block Indicator Criticality'
@ObjectModel.resultSet.sizeCategory: #XS
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.semanticKey: ['Active', 'MsgType', 'BooleanIndicator']
define view entity ZCJS_R_CSR_BO_IND_CRITICALITY
  as select from ZCJS_R_BOOL_IND_VH as block_active_error
{
  key cast( 'X' as boole_d )                       as Active,
  key cast( 'B' as zjs_de_syrkt )                  as MsgType,
  key block_active_error.value_position            as value_position,
  key block_active_error.language                  as language,
  key block_active_error.BooleanIndicator          as BooleanIndicator,
      block_active_error.BooleanIndicator_Text     as BooleanIndicator_Text,
      block_active_error.CriticalityRed            as BlockIndCriticality,
      cast( '3' as zjs_de_grfn_criticality_color ) as ActiveCriticality,
      case BooleanIndicator
      when 'X' then cast('Blocked' as val_text)
      else ' ' end                                 as BooleanIndicatorAlt_Text
}

union select from ZCJS_R_BOOL_IND_VH as block_active_warning
{
  key cast( 'X' as boole_d )                       as Active,
  key cast( 'A' as zjs_de_syrkt )                  as MsgType,
  key block_active_warning.value_position          as value_position,
  key block_active_warning.language                as language,
  key block_active_warning.BooleanIndicator        as BooleanIndicator,
      block_active_warning.BooleanIndicator_Text   as BooleanIndicator_Text,
      block_active_warning.CriticalityYellow       as BlockIndCriticality,
      cast( '3' as zjs_de_grfn_criticality_color ) as ActiveCriticality,
      case BooleanIndicator
      when 'X' then cast('Warning' as val_text)
      else ' ' end                                 as BooleanIndicatorAlt_Text
}


union select from ZCJS_R_BOOL_IND_VH as block_active_warning
{
  key cast( 'X' as boole_d )                       as Active,
  key cast( ' ' as zjs_de_syrkt )                  as MsgType,
  key block_active_warning.value_position          as value_position,
  key block_active_warning.language                as language,
  key block_active_warning.BooleanIndicator        as BooleanIndicator,
      block_active_warning.BooleanIndicator_Text   as BooleanIndicator_Text,
      cast( '0' as zjs_de_grfn_criticality_color ) as BlockIndCriticality,
      cast( '3' as zjs_de_grfn_criticality_color ) as ActiveCriticality,
      cast(' ' as val_text)                        as BooleanIndicatorAlt_Text
}

union select from ZCJS_R_BOOL_IND_VH as block_inactive1
{
  key cast( ' ' as boole_d )                       as Active,
  key cast( 'B' as zjs_de_syrkt )                  as MsgType,
  key block_inactive1.value_position               as value_position,
  key block_inactive1.language                     as language,
  key block_inactive1.BooleanIndicator             as BooleanIndicator,
      block_inactive1.BooleanIndicator_Text        as BooleanIndicator_Text,
      cast( '0' as zjs_de_grfn_criticality_color ) as BlockIndCriticality,
      cast( '0' as zjs_de_grfn_criticality_color ) as ActiveCriticality,
      cast(' ' as val_text)                        as BooleanIndicatorAlt_Text
}

union select from ZCJS_R_BOOL_IND_VH as block_inactive2
{
  key cast( ' ' as boole_d )                       as Active,
  key cast( 'A' as zjs_de_syrkt )                  as MsgType,
  key block_inactive2.value_position               as value_position,
  key block_inactive2.language                     as language,
  key block_inactive2.BooleanIndicator             as BooleanIndicator,
      block_inactive2.BooleanIndicator_Text        as BooleanIndicator_Text,
      cast( '0' as zjs_de_grfn_criticality_color ) as BlockIndCriticality,
      cast( '0' as zjs_de_grfn_criticality_color ) as ActiveCriticality,
      cast(' ' as val_text)                        as BooleanIndicatorAlt_Text
}

union select from ZCJS_R_BOOL_IND_VH as block_inactive2
{
  key cast( ' ' as boole_d )                       as Active,
  key cast( ' ' as zjs_de_syrkt )                  as MsgType,
  key block_inactive2.value_position               as value_position,
  key block_inactive2.language                     as language,
  key block_inactive2.BooleanIndicator             as BooleanIndicator,
      block_inactive2.BooleanIndicator_Text        as BooleanIndicator_Text,
      cast( '0' as zjs_de_grfn_criticality_color ) as BlockIndCriticality,
      cast( '0' as zjs_de_grfn_criticality_color ) as ActiveCriticality,
      cast(' ' as val_text)                        as BooleanIndicatorAlt_Text
}
