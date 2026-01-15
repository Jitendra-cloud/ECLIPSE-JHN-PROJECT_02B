@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Issues Interm. Data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
serviceQuality: #X,
sizeCategory: #S,
dataClass: #MIXED
}
define view entity zcjs_r_csr_issues_data
  as select from ZCJS_I_CSR_LOG as s
{
  key CsrID,
  key Matnr,
  key _Rule.RuleType           as RuleType,
      count( distinct RuleID ) as RuleIDCount
}
where
      MsgType = 'E'
  and RuleID  is not initial
group by
  CsrID,
  Matnr,
  _Rule.RuleType
