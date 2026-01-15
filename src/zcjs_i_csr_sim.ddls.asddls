@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Change Simulation'

define root view entity ZCJS_I_CSR_SIM
  as select from zdjs_csr_sim as CSR_Sim
  association [0..*] to ZCJS_I_CSR_LOG_ITEM as _LogDisplay          on  $projection.SimulationId = _LogDisplay.CsrID
                                                                    and $projection.Matnr        = _LogDisplay.Matnr
  association [0..1] to ZCJS_R_USER_NAME_VH  as _LocalCreatedByU     on  $projection.LocalCreatedBy = _LocalCreatedByU.UserID
  association [0..1] to ZCJS_R_USER_NAME_VH  as _LocalLastChangedByU on  $projection.LocalLastChangedBy = _LocalLastChangedByU.UserID
  association [0..1] to ZCJS_R_CSR_SYSU_VR  as _SySu_Text           on  $projection.SimulationResult = _SySu_Text.csr_sysu_ind

{
  key matnr                 as Matnr,
  key werks                 as Werks,
      current_status        as CurrentStatus,
      target_status         as TargetStatus,
      simulation_id         as SimulationId,
      sim_result            as SimulationResult,
      issues                as Issues,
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
      _LogDisplay,
      _LocalCreatedByU,
      _LocalLastChangedByU,
      _SySu_Text
}
