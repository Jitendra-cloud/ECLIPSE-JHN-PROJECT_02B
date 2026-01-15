@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'CSR: Notification'
@ObjectModel.semanticKey: [ 'Notiftype' ]
define root view entity ZCJS_C_CSR_NOTIF
  provider contract transactional_query
  as projection on ZCJS_I_CSR_NOTIF
{
  key ID,
  key Notiftype,
      Status,
      LocalLastChangedAt,

      /*Derived values*/
      _NtStInd_Text.NotStIndicator_Text as Status_Text,
      _NtStInd_Text.NotStIndCriticality as Status_Criticality,

      /*Associations*/
      _Recipients : redirected to ZCJS_C_CSR_NOT_I,
      _NtStInd_Text

}
