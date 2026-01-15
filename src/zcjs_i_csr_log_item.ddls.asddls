@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Log Display'
@ObjectModel.usageType:{
serviceQuality: #X,
sizeCategory: #S,
dataClass: #MIXED
}
@ObjectModel.semanticKey: [ 'LogLevel' , 'LogItem' ]
define root view entity ZCJS_I_CSR_LOG_ITEM
  as select from ZCJS_I_CSR_LOG
  association [0..*] to ZCJS_I_CSR_LOG_ITEM as _LogLevel3 on  $projection.LogLevel = '2'
                                                          and _LogLevel3.CsrID     = $projection.CsrID
                                                          and _LogLevel3.Matnr     = $projection.Matnr
                                                          and _LogLevel3.LogLevel  = '3'
                                                          and _LogLevel3.RuleID    = $projection.RuleID
{
  key CsrID,
  key Matnr,
  key LogItem,
      LogLevel,
      MsgType,
      MsgID,
      MsgNumber,
      MsgText,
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
      _MaterialText.maktx              as MaterialText,
      _Rule.DescriptionS               as RuleText,
      _MsgTypeText.csr_msgty_Text      as MsgTypeText,
      _MsgTypeText.MsgCriticality      as MsgCriticality,
      _Header.Csrnr                    as Csrnr,
      _Header.Werks                    as Werks,
      _Header._PlantText.name1         as PlantText,
      _Rule.RuleType                   as RuleType,
      _Rule._RuleTypeText.RuleTypeText as RuleTypeText,

      /* Associations */
      _Header,
      _MaterialText,
      _Rule,
      _MsgTypeText,
      _LogLevel3

}
