@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Change Scenario'
define root view entity ZCJS_I_CSR_SCEN
  as select from zdjs_csr_scen as CSR_Scenario

  association [0..1] to zdjs_t141t          as _CMStatText          on  CSR_Scenario.current_status = _CMStatText.mmsta
                                                                    and _CMStatText.spras           = $session.system_language
  association [0..1] to zdjs_t141t          as _TMStatText          on  CSR_Scenario.target_status = _TMStatText.mmsta
                                                                    and _TMStatText.spras          = $session.system_language
  association [0..*] to ZCJS_I_CSR_RXS      as _Rules               on  _Rules.CurrentStatus = $projection.CurrentStatus
                                                                    and _Rules.TargetStatus  = $projection.TargetStatus
  association [0..1] to ZCJS_R_USER_NAME_VH as _LocalCreatedByU     on  $projection.LocalCreatedBy = _LocalCreatedByU.UserID
  association [0..1] to ZCJS_R_USER_NAME_VH as _LocalLastChangedByU on  $projection.LocalLastChangedBy = _LocalLastChangedByU.UserID

{
  key current_status        as CurrentStatus,
  key target_status         as TargetStatus,
      description           as Description,
      active                as Active,
      automatic             as Automatic,
      time_from             as TimeFrom,
      time_to               as TimeTo,
      deep                  as Deep,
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
      _CMStatText,
      _TMStatText,
      _Rules,
      _LocalCreatedByU,
      _LocalLastChangedByU
}
