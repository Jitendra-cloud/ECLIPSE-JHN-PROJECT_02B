@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'CSR: Log Display (Projection: Request)'
@ObjectModel.semanticKey: [ 'Matnr' , 'LogLevel' , 'LogItem' ]
define root view entity ZCJS_C_CSR_LOG_ITEM_REQ
  provider contract transactional_query
  as projection on ZCJS_I_CSR_LOG_ITEM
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
      LocalCreatedBy,
      LocalCreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt,

      /*descriptions and association values*/
      MaterialText,
      RuleText,
      MsgTypeText,
      MsgCriticality,
      Csrnr,
      Werks,
      RuleType,

      /* Associations */
      _Header    : redirected to zcjs_c_csr_head,
      _MaterialText,
      _Rule      : redirected to ZCJS_C_CSR_RULE,
      _MsgTypeText,
      _LogLevel3 : redirected to ZCJS_C_CSR_LOG_ITEM_R3

}
where
     LogLevel = '1'
  or LogLevel = '2'
