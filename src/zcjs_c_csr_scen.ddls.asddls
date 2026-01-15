@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for ZPLM_I_CSR_SCEN'
@ObjectModel.semanticKey: [ 'CurrentStatus', 'TargetStatus' ]

define root view entity ZCJS_C_CSR_SCEN
  provider contract transactional_query
  as projection on ZCJS_I_CSR_SCEN
{
      @ObjectModel.text.element: [ 'CMStatText' ]
  key CurrentStatus,
      @ObjectModel.text.element: [ 'TMStatText' ]
  key TargetStatus,
      Description,
      Active,
      Automatic,
      TimeFrom,
      TimeTo,
      Deep,
      LocalLastChangedAt,
      LocalCreatedAt,
      @ObjectModel.text.element: [ 'LocalCreatedByU' ]
      LocalCreatedBy,
      @ObjectModel.text.element: [ 'LocalLastChangedByU' ]
      LocalLastChangedBy,

      /*descriptions*/
      _CMStatText.mtstb             as CMStatText,
      _TMStatText.mtstb             as TMStatText,
      _LocalCreatedByU.UserName     as LocalCreatedByU,
      _LocalLastChangedByU.UserName as LocalLastChangedByU,

      /*associations*/
      _CMStatText,
      _TMStatText,
      _Rules : redirected to ZCJS_C_CSR_RXS
}
