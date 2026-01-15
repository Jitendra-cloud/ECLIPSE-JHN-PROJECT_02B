@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Assignee Value Help'
//@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['UserID']
@Search.searchable: true
define view entity zcjs_r_assig_vh
  as select from zcjs_r_csr_assig_data as s
{
      // @UI.hidden: true
      @EndUserText.label: 'Plant'
      @EndUserText.quickInfo: 'Plant'
  key s.Werks                                                                                                  as Werks,
      // @UI.hidden: true
      @EndUserText.label: 'User'
      @EndUserText.quickInfo: 'System User'
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.7 }
  key s.UserID                                                                                                 as UserID,
      // @UI.hidden: true
      @EndUserText.label: 'User Name'
      @EndUserText.quickInfo: 'System User Name'
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.7 }
      s.UserLongName                                                                                           as UserName,

      @UI.hidden: true
      @EndUserText.label: 'User'
      @EndUserText.quickInfo: 'System User'
      concat_with_space( s.UserLongName, concat_with_space('(', concat_with_space(s.UserID, ')' , 1) , 1) , 1) as Description
}
