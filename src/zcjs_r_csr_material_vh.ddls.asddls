@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Value Help'
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['materialID']
@Search.searchable: true
define view entity ZCJS_R_CSR_MATERIAL_VH
  as select from zdjs_mara as csr_material_vh
  association [0..1] to zdjs_makt as _matDescription on  csr_material_vh.matnr = _matDescription.matnr
                                                     and _matDescription.spras = $session.system_language
{
      @EndUserText.label: 'Product'
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.7 }
  key matnr                 as materialID,
      @UI.hidden: true
  key _matDescription.spras,
      @EndUserText.label: 'Product Description'
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.7 }
      _matDescription.maktx as matDescription,
      @EndUserText.label: 'External Product ID'
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.7 }
      bismt                 as ExtProductID
}
