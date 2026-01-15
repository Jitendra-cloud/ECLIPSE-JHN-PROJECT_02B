@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Issues aggregation at item level'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
serviceQuality: #X,
sizeCategory: #S,
dataClass: #MIXED
}
define view entity ZCJS_R_AGGR_ISSUE_H
  as select from ZCJS_R_CSR_ISSUES_H_DATA as t1
{
  key t1.CsrID         as CsrID,
      sum(RuleIDCount) as Issues_H_Count
}
group by
  CsrID
