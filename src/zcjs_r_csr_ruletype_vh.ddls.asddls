@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR Rule Type Value Help'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['RuleTypeID']
define view entity ZCJS_R_CSR_RULETYPE_VH
  as select from ZCJS_R_CSR_RULETYPE2_VH as csr_ruletype_vh
{
      @EndUserText.label: 'Rule Type ID'
  key RuleTypeID,
      @UI.hidden: true
      @EndUserText.label: 'Rule Type'
      RuleTypeText
}
