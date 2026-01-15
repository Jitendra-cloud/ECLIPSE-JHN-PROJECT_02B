@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Issues Interm. Data for header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
serviceQuality: #X,
sizeCategory: #S,
dataClass: #MIXED
}
define view entity ZCJS_R_CSR_ISSUES_H_DATA
  as select from ZCJS_I_CSR_LOG as s
{
  key CsrID,
  key _Rule.RuleType           as RuleType,
      count( distinct RuleID ) as RuleIDCount
}
where
      MsgType = 'E'
  and RuleID  is not initial
group by
  CsrID,
  _Rule.RuleType
