@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for ZPLM_I_CSR_PARAM'
@ObjectModel.semanticKey: [ 'Identifier', 'Item' ]
define root view entity ZCJS_C_CSR_PARAM
  provider contract transactional_query
  as projection on ZCJS_I_CSR_PARAM
{
  key ID,
      Identifier,
      Item,
      Sign,
      Opti,
      Parameter1,
      Parameter2,
      Parameter3,
      Parameter4,
      Parameter5,
      IdentifierDesc,
      ParameterDesc,
      Active,
      Documentation,
      LocalLastChangedAt,
      LocalCreatedAt,
      @ObjectModel.text.element: [ 'LocalCreatedByU' ]
      LocalCreatedBy,
      @ObjectModel.text.element: [ 'LocalLastChangedByU' ]
      LocalLastChangedBy,

      /*descriptions*/
      _LocalCreatedByU.UserName     as LocalCreatedByU,
      _LocalLastChangedByU.UserName as LocalLastChangedByU
}
