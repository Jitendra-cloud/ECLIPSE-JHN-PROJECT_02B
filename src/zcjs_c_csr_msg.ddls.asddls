@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for ZCJS_I_CSR_MSG'
@ObjectModel.semanticKey: [ 'MsgType', 'Language' ]
define view entity zcjs_c_csr_msg
  as projection on ZCJS_I_CSR_MSG
{
  key RuleUUID,
      @ObjectModel.text.element: [ 'MsgTypeText' ]
      @UI.textArrangement: #TEXT_ONLY
  key MsgType,

      @ObjectModel.text.element: [ 'languageDescription' ]
      @UI.textArrangement: #TEXT_ONLY
  key Language,
      MsgText,
      Active,
      LocalLastChangedAt,

      _MsgTypeText.csr_msgty_Text as MsgTypeText,
      _MsgTypeText.MsgCriticality as MsgCriticality,
      _language.Description       as languageDescription,


      /* Associations */
      _CSR_Rule : redirected to parent ZCJS_C_CSR_RULE,
      _language,
      _MsgTypeText
}
