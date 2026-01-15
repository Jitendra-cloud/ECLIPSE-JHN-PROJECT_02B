@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Change Status Request: Log'
define view entity ZCJS_I_CSR_LOG
  as select from zdjs_csr_log as CSR_Log

  association [0..1] to zdjs_makt              as _MaterialText on  CSR_Log.matnr       = _MaterialText.matnr
                                                                and _MaterialText.spras = $session.system_language
  association [1]    to ZCJS_I_CSR_RULE        as _Rule         on  _Rule.RuleID = $projection.RuleID

  association [0..1] to ZCJS_R_CSR_MSGTY_VH    as _MsgTypeText  on  _MsgTypeText.csr_msgty = $projection.MsgType
  association        to parent zcjs_i_csr_head as _Header       on  $projection.CsrID = _Header.ID

{
  key csr_id                as CsrID,
  key matnr                 as Matnr,
  key log_item              as LogItem,
      log_level             as LogLevel,
      msg_type              as MsgType,
      msg_id                as MsgID,
      msg_number            as MsgNumber,
      msg_text              as MsgText,
      rule_id               as RuleID,
      msg_par1              as MsgPar1,
      msg_par2              as MsgPar2,
      msg_par3              as MsgPar3,
      msg_par4              as MsgPar4,
      changed_on            as ChangedOn,
      changed_at            as ChangedAt,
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
      _Header,
      _MaterialText,
      _Rule,
      _MsgTypeText
}
