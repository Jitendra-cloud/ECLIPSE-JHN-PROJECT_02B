@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Message suitable for rule execution VH'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['MsgNumber']
define view entity ZCJS_R_CSR_RULE_MSG_VH
  as select from zdjs_t100 as T
{
      @EndUserText.label: 'MsgNumber'
      @EndUserText.quickInfo: 'MsgNumber'
  key T.msgnr as MsgNumber,
      @EndUserText.label: 'MsgText'
      @EndUserText.quickInfo: 'MsgText'
      text    as MsgText
}
where
      T.sprsl = $session.system_language
  and T.arbgb =       'ZPLM_GAP33'
  and T.msgnr between '101' and '199'
