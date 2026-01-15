@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Role Based Access (Projection)'
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'Werks', 'AccessIndicator', 'Role' ]
@Search.searchable: true
define root view entity ZCJS_C_CSR_AUTH
  provider contract transactional_query
  as projection on zcjs_i_csr_auth
{
      @ObjectModel.text.element: [ 'PlantText' ]
  key Werks,
      @ObjectModel.text.element: [ 'AccessIndicator_Text' ]
  key AccessIndicator,
      @ObjectModel.text.element: [ 'Role_Text' ]
  key Role,
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.7 }
      Description,
      Active,
      LocalLastChangedAt,
      LocalCreatedAt,
      @ObjectModel.text.element: [ 'LocalCreatedByU' ]
      LocalCreatedBy,
      @ObjectModel.text.element: [ 'LocalLastChangedByU' ]
      LocalLastChangedBy,

      /*descriptions*/
      _PlantText.name1                  as PlantText,
      _Role_Text.text                   as Role_Text,
      _AccInd_Text.AccessIndicator_Text as AccessIndicator_Text,
      _LocalCreatedByU.UserName         as LocalCreatedByU,
      _LocalLastChangedByU.UserName     as LocalLastChangedByU


}
