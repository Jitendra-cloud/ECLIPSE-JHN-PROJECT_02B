@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Cockpit relevant item data'
@ObjectModel.usageType:{
serviceQuality: #X,
sizeCategory: #S,
dataClass: #MIXED
}
define view entity ZCJS_R_CSR_RELEVITEM_DATA
  as select from ZCJS_R_CSR_ITEM_DATA as IData
{
  key IData.Matnr               as Matnr,
  key IData.Werks               as Werks,
      max(IData.LocalCreatedAt) as LocalCreatedAt
}
//where
//      IData.CsrHStatus <> 'H1' // Ignore New-Draft request
//  and IData.CsrHStatus <> 'H6' // Ignore Closed request
//  and IData.CsrHStatus <> 'H7' // Ignore Cancelled request
group by
  Matnr,
  Werks
