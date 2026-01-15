@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Cockpit items data'
@ObjectModel.usageType:{
serviceQuality: #X,
sizeCategory: #S,
dataClass: #MIXED
}
define view entity ZCJS_R_CSR_ITEM_COMB_DATA
  as select from ZCJS_R_CSR_RELEVITEM_DATA as R
  association [1] to ZCJS_R_CSR_ITEM_DATA as _CSRItem on  R.Matnr          = _CSRItem.Matnr
                                                      and R.Werks          = _CSRItem.Werks
                                                      and R.LocalCreatedAt = _CSRItem.LocalCreatedAt
{
  key R.Matnr          as Matnr,
  key R.Werks          as Werks,
      R.LocalCreatedAt as LocalCreatedAt,

      /*associations*/
      _CSRItem
}
