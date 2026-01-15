@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Class suitable for rule execution VH'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['ClassName']
define view entity ZCJS_R_CSR_RULE_CLASS2_VH
  as select from zdjs_seometarel as C

  association [0..1] to zdjs_seoclasstx as _ClassDesc on  _ClassDesc.clsname = C.clsname
                                                 and _ClassDesc.langu   = $session.system_language
{
      @EndUserText.label: 'Class Name'
      @EndUserText.quickInfo: 'Class Name'
      @ObjectModel.text.element: [ 'ClassDescription' ]
      @UI.textArrangement: #TEXT_ONLY
  key C.clsname           as ClassName,
      @EndUserText.label: 'Description'
      @EndUserText.quickInfo: 'Class Description'
      _ClassDesc.descript as ClassDescription
}
where
      C.refclsname = 'ZIF_PLM_CSR_RULE_TESTABLE'
  and C.reltype    = '1'
  and C.version    = '1'
