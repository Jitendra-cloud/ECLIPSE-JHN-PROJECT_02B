@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Rule x Scenario'
define root view entity ZCJS_I_CSR_RXS
  as select from zdjs_csr_rxs as CSR_Rule_Scenario
  association [1] to ZCJS_I_CSR_SCEN as _Scenario on  _Scenario.CurrentStatus = $projection.CurrentStatus
                                                  and _Scenario.TargetStatus  = $projection.TargetStatus
  association [1] to ZCJS_I_CSR_RULE as _Rule     on  _Rule.ID = $projection.RuleUUID

{
  key current_status        as CurrentStatus,
  key target_status         as TargetStatus,
  key ruleuuid              as RuleUUID,
      active                as active,

      @Semantics.user.createdBy: true
      local_created_by      as LocalCreatedBy,
      @Semantics.systemDateTime.createdAt: true
      local_created_at      as LocalCreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,

      /*associations*/
      _Scenario,
      _Rule
}
