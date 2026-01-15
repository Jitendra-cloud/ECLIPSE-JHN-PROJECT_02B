@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Plant Value Help'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['werks']
define view entity zcjs_r_csr_plant_vh
  as select from zdjs_t001w as csr_plant_vh
{
      @EndUserText.label: 'Plant ID'
      @EndUserText.quickInfo: 'Plant ID'
      @UI.textArrangement: #TEXT_LAST
      @ObjectModel.text.element: [ 'werks_Text' ]
  key werks,
      @Semantics.language: true
      @UI.hidden: true
  key spras,
      @EndUserText.label: 'Plant Description'
      @EndUserText.quickInfo: 'Plant Description'
      @Consumption.valueHelpDefault.display: true
      @Semantics.text: true
      name1 as werks_Text
}
where
  spras = $session.system_language
