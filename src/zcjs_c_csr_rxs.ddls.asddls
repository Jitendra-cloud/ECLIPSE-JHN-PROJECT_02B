@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for ZPLM_I_CSR_RXS'
@ObjectModel.semanticKey: [ 'RuleID' ]
define root view entity ZCJS_C_CSR_RXS
  provider contract transactional_query
  as projection on ZCJS_I_CSR_RXS
{
  key CurrentStatus,
  key TargetStatus,
  key RuleUUID,
      active,
      LocalLastChangedAt,

      /*descriptions*/
      @ObjectModel.text.element: [ 'RuleText' ]
      _Rule.RuleID       as RuleID,
      _Rule.DescriptionS as RuleText,
      _Rule.Active       as RuleActive,
      _Rule.RuleRef      as RuleRef,


      /* Associations */
      _Scenario : redirected to ZCJS_C_CSR_SCEN,
      _Rule     : redirected to ZCJS_C_CSR_RULE
}
