@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Role Value Help'
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['agr_name']
@Search.searchable: true
define view entity ZCJS_R_ROLE_VH
  as select from zdjs_agr_define as csr_role_vh
  association [0..1] to zdjs_agr_texts as _Role_Text on csr_role_vh.agr_name = _Role_Text.agr_name
{
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.8 }
  key agr_name,

      @UI.hidden: true
      @Semantics.language: true
  key _Role_Text.spras,

      @EndUserText.label: 'Role Description'
      @EndUserText.quickInfo: 'Role Description'
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.8 }
      _Role_Text.text as Role_Text
}
where
      _Role_Text.line  = '00000'
  and _Role_Text.spras = $session.system_language
