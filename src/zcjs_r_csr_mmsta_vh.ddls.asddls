@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Status Value Help'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['mmsta']
define view entity ZCJS_R_CSR_MMSTA_VH
  as select from zdjs_t141t as csr_mmsta_vh
{
      @UI.textArrangement: #TEXT_LAST
      @ObjectModel.text.element: [ 'mmsta_Text' ]
  key mmsta,
      @UI.hidden: true
      @Semantics.language: true
  key spras,
      @UI.hidden: true
      @EndUserText.label: 'Material Status'
      @EndUserText.quickInfo: 'Material Status'
      @Consumption.valueHelpDefault.display: true
      @Semantics.text: true
      mtstb as mmsta_Text
}
where
  spras = $session.system_language
