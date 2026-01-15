@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Value Help'
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['materialID', 'PlantID']
@Search.searchable: true
define view entity ZCJS_R_CSR_MATERIAL_PLANT_VH
  as select from zdjs_marc as csr_material_plant_vh
  association [0..1] to zdjs_makt as _matDescription on  csr_material_plant_vh.matnr = _matDescription.matnr
                                                     and _matDescription.spras         = $session.system_language
{
      @EndUserText.label: 'Product'
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.7 }
      @UI.lineItem: [ { position: 10 , importance: #HIGH } ]
  key matnr               as materialID,
      @EndUserText.label: 'Plant'
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 1 }
      @UI.lineItem: [ { position: 20 , importance: #HIGH } ]
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZCJS_R_CSR_PLANT_VH', element: 'werks' } }]
  key werks                 as PlantID,
      @UI.hidden: true
  key _matDescription.spras,
      @EndUserText.label: 'Product Description'
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.7 }
      @UI.lineItem: [ { position: 30 , importance: #LOW } ]
      _matDescription.maktx as matDescription

      /*associations*/
//      _Plant
}
