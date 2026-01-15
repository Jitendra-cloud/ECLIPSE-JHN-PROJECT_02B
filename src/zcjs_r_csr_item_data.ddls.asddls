@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Cockpit items data'
@ObjectModel.usageType:{
serviceQuality: #X,
sizeCategory: #S,
dataClass: #MIXED
}
define view entity ZCJS_R_CSR_ITEM_DATA
  as select from ZCJS_I_CSR_ITEM as I
{
  key I.Matnr            as Matnr,
  key _Header.Werks      as Werks,
      I.CsrID            as CsrID,
      _Header.CsrHStatus as CsrHStatus,
      I.CsrIStatus       as CsrIStatus,
      I.CsrComments      as CsrComments,
      I.TargetStatus     as TargetStatus,
      I.LocalCreatedAt   as LocalCreatedAt,

      /*associations*/
      _Header
}
