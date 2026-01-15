@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'User Name Value Help'
@ObjectModel.dataCategory: #TEXT
//@ObjectModel.semanticKey: ['UserID']
@Search.searchable: true
define view entity ZCJS_R_USER_NAME_VH
  as select from zdjs_usr21 as u1
  association [0..1] to zdjs_adrp as _UserName on u1.persnumber = _UserName.persnumber
{

      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.8 }
  key u1.bname            as UserID,

      @EndUserText.label: 'User'
      @EndUserText.quickInfo: 'System User'
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.8 }
      _UserName.name_text as UserName
}
