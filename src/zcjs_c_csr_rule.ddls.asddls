@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for ZPLM_I_CSR_RULE'
@ObjectModel.semanticKey: [ 'RuleID' ]
@Search.searchable: true
define root view entity ZCJS_C_CSR_RULE
  provider contract transactional_query
  as projection on ZCJS_I_CSR_RULE
{
  key ID,
      @ObjectModel.text.element: [ 'DescriptionS' ]
      RuleID,
      RuleRef,
      @ObjectModel.text.element: [ 'RuleTypeText' ]
      RuleType,
      @ObjectModel.text.element: [ 'ClassDescription' ]
      ClassName,
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.7 }
      DescriptionS,
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.7 }
      DescriptionL,
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.7 }
      QueryOverview,
      @Search: { defaultSearchElement: true, ranking: #MEDIUM, fuzzinessThreshold: 0.7 }
      Comments,
      @Search: { defaultSearchElement: true, ranking: #LOW, fuzzinessThreshold: 0.7 }
      RuleCheck,
      @ObjectModel.text.element: [ 'MsgTrueText' ]
      MessageTrue,
      @ObjectModel.text.element: [ 'MsgFalseText' ]
      MessageFalse,
      Active,
      LocalLastChangedAt,
      LocalCreatedAt,
      @ObjectModel.text.element: [ 'LocalCreatedByU' ]
      LocalCreatedBy,
      @ObjectModel.text.element: [ 'LocalLastChangedByU' ]
      LocalLastChangedBy,

      /*descriptions*/
      _RuleTypeText.RuleTypeText    as RuleTypeText,
      _RuleTypeText.icon            as RuleIcon,
      _ClassText.ClassDescription   as ClassDescription,
      _MsgTrueText.MsgText          as MsgTrueText,
      _MsgFalseText.MsgText         as MsgFalseText,
      _LocalCreatedByU.UserName     as LocalCreatedByU,
      _LocalLastChangedByU.UserName as LocalLastChangedByU,

      /*associations*/
      _CSR_CustomMsg : redirected to composition child zcjs_c_csr_msg,
      _ClassText,
      _MsgTrueText,
      _MsgFalseText,
      _ScenarioX     : redirected to ZCJS_C_CSR_RXS_DISP
}
