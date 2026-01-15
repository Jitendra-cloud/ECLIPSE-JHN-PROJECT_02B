@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for ZPLM_I_CSR_LOG'
@ObjectModel.semanticKey: [ 'Matnr' , 'LogItem' ]
define view entity ZCJS_C_CSR_LOG
  as projection on ZCJS_I_CSR_LOG
{
  key CsrID,
      @ObjectModel.text.element: [ 'MaterialText' ]
  key Matnr,
  key LogItem,
      LogLevel,
      @ObjectModel.text.element: [ 'MsgTypeText' ]
      @UI.textArrangement: #TEXT_ONLY
      MsgType,
      MsgID,
      MsgNumber,
      MsgText,
      @ObjectModel.text.element: [ 'RuleText' ]
      RuleID,
      MsgPar1,
      MsgPar2,
      MsgPar3,
      MsgPar4,
      ChangedOn,
      ChangedAt,
      LocalLastChangedAt,

      /*descriptions*/
      _MaterialText.maktx         as MaterialText,
      _Rule.DescriptionS          as RuleText,
      _MsgTypeText.csr_msgty_Text as MsgTypeText,
      _MsgTypeText.MsgCriticality as MsgCriticality,

      /* Associations */
      _Header : redirected to parent zcjs_c_csr_head,
      _MaterialText,
      _Rule   : redirected to ZCJS_C_CSR_RULE,
      _MsgTypeText

}
