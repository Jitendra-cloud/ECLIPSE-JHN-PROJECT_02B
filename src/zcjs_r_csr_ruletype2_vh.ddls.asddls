@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR Rule Type Value Help'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['RuleTypeID']
define view entity ZCJS_R_CSR_RULETYPE2_VH
  as select from zdjs_ta_params as csr_ruletype_vh
{
      @UI.hidden: true
  key item,
      @UI.hidden: true
      @Semantics.language: true
  key cast( parameter2 as sylangu)                   as language,
      @EndUserText.label: 'Rule Type ID'
      @ObjectModel.text.element: [ 'RuleTypeText' ]
      cast( parameter1 as zjs_de_grfn_mw_rule_type ) as RuleTypeID,
      @EndUserText.label: 'Rule Type'
      parameter_desc                                 as RuleTypeText,
      identifier_desc                                as icon
}
where
      proc_area  = 'PLM'
  and dev_id     = 'GAP33'
  and identifier = 'RULE_TYPE'
  and active     = 'X'
