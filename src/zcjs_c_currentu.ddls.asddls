@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Profiles assigned to current user'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.semanticKey: [ 'Werks', 'AccessIndicator', 'Role' ]
define root view entity ZCJS_C_CURRENTU
  provider contract transactional_query
  as projection on ZCJS_I_CSR_CURRENTU
{
      @ObjectModel.text.element: [ 'PlantText' ]
  key Werks,
      @ObjectModel.text.element: [ 'AccessIndicator_Text' ]
  key AccessIndicator,
      @ObjectModel.text.element: [ 'Role_Text' ]
  key Role,

      /*descriptions*/
      _PlantText.name1                  as PlantText,
      _Role_Text.text                   as Role_Text,
      _AccInd_Text.AccessIndicator_Text as AccessIndicator_Text

}
