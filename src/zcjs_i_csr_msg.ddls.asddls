@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Custom Message for Rules'
define view entity ZCJS_I_CSR_MSG
  as select from zdjs_csr_msg as CSR_CustomMsg
  association        to parent ZCJS_I_CSR_RULE as _CSR_Rule    on  $projection.RuleUUID = _CSR_Rule.ID
  association [0..1] to ZCJS_R_CSR_MSGTY_VH    as _MsgTypeText on  _MsgTypeText.csr_msgty = $projection.MsgType
  association [0..1] to ZCJS_R_LANGUAGE2_VH    as _language    on  _language.LanguageKey = $projection.Language
                                                               and _language.Description <> ''

{
  key rule_uuid             as RuleUUID,
  key msg_type              as MsgType,
  key language              as Language,
      msg_text              as MsgText,
      active                as Active,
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

      /*Associations*/
      _CSR_Rule,
      _MsgTypeText,
      _language
}
