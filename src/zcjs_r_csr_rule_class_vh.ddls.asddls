@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Class suitable for rule execution VH'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['ClassName']
define view entity ZCJS_R_CSR_RULE_CLASS_VH
  as select from ZCJS_R_CSR_RULE_CLASS2_VH as C
{
      @EndUserText.label: 'Class Name'
      @EndUserText.quickInfo: 'Class Name'
  key ClassName,
      @UI.hidden: true
      @EndUserText.label: 'Description'
      @EndUserText.quickInfo: 'Class Description'
      ClassDescription
}
