@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Language Value Help'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['LanguageKey']
@Search.searchable: true
define view entity ZCJS_R_LANGUAGE2_VH
  as select from zdjs_t002t
{
      @UI.hidden: true
      @Semantics.language: true
  key spras as UserLanguage,

      @EndUserText.label: 'Lang. Key'
      @EndUserText.quickInfo: 'Language Key'
      @ObjectModel.text.element: [ 'Description' ]
      @UI.textArrangement: #TEXT_ONLY
  key sprsl as LanguageKey,

      @EndUserText.label: 'Language'
      @EndUserText.quickInfo: 'Language'
      @Semantics.text: true
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.7 }
      sptxt as Description
}
where
  spras = $session.system_language
