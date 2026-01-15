@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for ZPLM_I_CSR_RXS'
@ObjectModel.semanticKey: [ 'ScenarioDescription', 'CurrentStatus', 'TargetStatus' ]
define root view entity ZCJS_C_CSR_RXS_DISP
  provider contract transactional_query
  as projection on ZCJS_I_CSR_RXS
{
      @ObjectModel.text.element: [ 'CMStatText' ]
  key CurrentStatus,
      @ObjectModel.text.element: [ 'TMStatText' ]
  key TargetStatus,
  key RuleUUID,
      active,
      LocalLastChangedAt,

      _Scenario._CMStatText.mtstb as CMStatText,
      _Scenario._CMStatText.mtstb as TMStatText,
      _Scenario.Description       as ScenarioDescription,
      _Scenario.Active            as ScenarioActive,
      _Rule.RuleID                as RuleID,

      /* Associations */
      _Scenario : redirected to ZCJS_C_CSR_SCEN,
      _Rule     : redirected to ZCJS_C_CSR_RULE
}
