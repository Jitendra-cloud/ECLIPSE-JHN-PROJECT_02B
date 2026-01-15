@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Issues aggregation at item level'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
serviceQuality: #X,
sizeCategory: #S,
dataClass: #MIXED
}
define view entity zcjs_r_csr_aggr_issue_i
  as select from zcjs_r_csr_issues_data as t1
{
  key t1.CsrID         as CsrID,
  key Matnr,
      sum(RuleIDCount) as Issues_I_Count
}
group by
  CsrID,
  Matnr
