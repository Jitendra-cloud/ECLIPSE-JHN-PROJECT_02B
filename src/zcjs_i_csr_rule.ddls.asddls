@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Change Rule'
define root view entity ZCJS_I_CSR_RULE
  as select from zdjs_csr_rule as CSR_Rule

  composition [0..*] of ZCJS_I_CSR_MSG           as _CSR_CustomMsg

  association [0..1] to ZCJS_R_CSR_RULETYPE2_VH  as _RuleTypeText        on $projection.RuleType = _RuleTypeText.RuleTypeID
  association [0..1] to ZCJS_R_CSR_RULE_CLASS_VH as _ClassText           on $projection.ClassName = _ClassText.ClassName
  association [0..1] to ZCJS_R_CSR_RULE_MSG_VH   as _MsgTrueText         on $projection.MessageTrue = _MsgTrueText.MsgNumber
  association [0..1] to ZCJS_R_CSR_RULE_MSG_VH   as _MsgFalseText        on $projection.MessageFalse = _MsgFalseText.MsgNumber
  association [0..*] to ZCJS_I_CSR_RXS           as _ScenarioX           on _ScenarioX.RuleUUID = CSR_Rule.id
  association [0..1] to ZCJS_R_USER_NAME_VH      as _LocalCreatedByU     on $projection.LocalCreatedBy = _LocalCreatedByU.UserID
  association [0..1] to ZCJS_R_USER_NAME_VH      as _LocalLastChangedByU on $projection.LocalLastChangedBy = _LocalLastChangedByU.UserID

{
  key id                    as ID,
      rule_id               as RuleID,
      ruleref               as RuleRef,
      ruletype              as RuleType,
      clsname               as ClassName,
      description_s         as DescriptionS,
      description_l         as DescriptionL,
      query_overview        as QueryOverview,
      comments              as Comments,
      rule_check            as RuleCheck,
      message_true          as MessageTrue,
      message_false         as MessageFalse,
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

      /*associations*/
      _CSR_CustomMsg,
      _RuleTypeText,
      _ClassText,
      _MsgTrueText,
      _MsgFalseText,
      _ScenarioX,
      _LocalCreatedByU,
      _LocalLastChangedByU
}
