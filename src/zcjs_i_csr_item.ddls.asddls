@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Change Status Request: Item'

define view entity ZCJS_I_CSR_ITEM
  as select from zdjs_csr_item as CSR_Item

  association        to parent zcjs_i_csr_head  as _Header          on  $projection.CsrID = _Header.ID
  association [0..1] to ZCJS_R_CSR_STAT_I_VH    as _CSRIStatus_Text on  $projection.CsrIStatus = _CSRIStatus_Text.csr_i_status

  association [0..1] to zdjs_makt               as _MaterialText    on  CSR_Item.matnr      = _MaterialText.matnr
                                                                    and _MaterialText.spras = $session.system_language
  association [0..1] to zdjs_t141t              as _CMStatText      on  CSR_Item.current_status = _CMStatText.mmsta
                                                                    and _CMStatText.spras       = $session.system_language
  association [0..1] to zdjs_t141t              as _TMStatText      on  CSR_Item.target_status = _TMStatText.mmsta
                                                                    and _TMStatText.spras      = $session.system_language
  association [0..1] to ZCJS_I_CSR_SIM          as _Simulation      on  CSR_Item.csr_id = _Simulation.SimulationId
                                                                    and CSR_Item.matnr  = _Simulation.Matnr
  association [0..1] to zcjs_r_csr_aggr_issue_i as _IssueCounterI   on  $projection.CsrID = _IssueCounterI.CsrID
                                                                    and $projection.Matnr = _IssueCounterI.Matnr
  association [0..*] to ZCJS_I_CSR_LOG_ITEM     as _LogDisplay      on  CSR_Item.csr_id = _LogDisplay.CsrID
                                                                    and CSR_Item.matnr  = _LogDisplay.Matnr


{
  key csr_id                as CsrID,
  key matnr                 as Matnr,
      current_status        as CurrentStatus,
      target_status         as TargetStatus,
      csr_i_status          as CsrIStatus,
      csr_comments          as CsrComments,
      @Semantics.user.createdBy: true
      local_created_by      as LocalCreatedBy,
      @Semantics.systemDateTime.createdAt: true
      local_created_at      as LocalCreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt, //ETag
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,


      /*associations*/
      _Header,
      _Simulation,
      _LogDisplay,
      _IssueCounterI,
      _MaterialText,
      _CMStatText,
      _TMStatText,
      _CSRIStatus_Text
}
