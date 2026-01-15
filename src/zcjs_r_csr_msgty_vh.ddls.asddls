@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR Message Type Value Help'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['csr_msgty']
define view entity ZCJS_R_CSR_MSGTY_VH
  as select from ZCJS_R_CSR_MSGTY2_VH as csr_msgty_vh
{
      @UI.hidden: true
  key language,
      @UI.hidden: true
  key csr_msgty,
      @UI.hidden: true
      Description,
      @EndUserText.label: 'Msg. Type'
      @EndUserText.quickInfo: 'Msg. Type'
      csr_msgty_Text,
      @UI.hidden: true
      MsgCriticality,
      @UI.hidden: true
      MsgSimplicity
}
