@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for ZPLM_I_CSR_NOT_I'
@ObjectModel.semanticKey: [ 'Recipientaddr' ]
define root view entity ZCJS_C_CSR_NOT_I
  provider contract transactional_query
  as projection on ZCJS_I_CSR_NOT_I
{
  key ID,
  key Notiftype,
      @ObjectModel.text.element: [ 'NotRTIndicator_Text' ]
      @UI.textArrangement: #TEXT_ONLY
  key Recipienttype,
  key LogItem,
      Recipientaddr,
      LocalLastChangedAt,

      /*descriptions*/
      _NtNRInd_Text.NotRTIndicator_Text as NotRTIndicator_Text,

      /*Associations*/
      _NotifHeader : redirected to ZCJS_C_CSR_NOTIF,
      _NtNRInd_Text
}
