@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Language Value Help'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['LanguageKey']
@Search.searchable: true
define view entity ZCJS_R_LANGUAGE_VH
  as select from ZCJS_R_LANGUAGE2_VH
{

      @UI.hidden: true
      @EndUserText.label: 'Lang. Key'
      @EndUserText.quickInfo: 'Language Key'
      @ObjectModel.text.element: [ 'Description' ]
      @UI.textArrangement: #TEXT_ONLY
  key LanguageKey,

      @EndUserText.label: 'Language'
      @EndUserText.quickInfo: 'Language'
      @Semantics.text: true
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.7 }
      Description

}
