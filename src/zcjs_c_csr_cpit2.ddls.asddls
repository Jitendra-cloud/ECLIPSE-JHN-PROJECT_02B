@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for ZPLM_I_CSR_CPIT2'
@ObjectModel.semanticKey: [ 'matnr', 'werks' ]
@Search.searchable: true
define root view entity ZCJS_C_CSR_CPIT2
  provider contract transactional_query
  as projection on ZCJS_I_CSR_CPIT2
{
  key matnr,
  key werks,
      @ObjectModel.text.element: [ 'MStatText' ]
      mmsta,
      Csrnr,
      @ObjectModel.text.element: [ 'ChStRequestor_Text' ]
      ChStRequestor,
      @ObjectModel.text.element: [ 'ChStProcessor_Text' ]
      ChStProcessor,
      @ObjectModel.text.element: [ 'CSRHStatus_Text' ]
      @UI.textArrangement: #TEXT_ONLY
      CsrHStatus,
      @ObjectModel.text.element: [ 'CSRIStatus_Text' ]
      @UI.textArrangement: #TEXT_ONLY
      CsrIStatus,
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.7 }
      CsrComments,
      ongoing_Change,
      @ObjectModel.text.element: [ 'TMStatText' ]
      TargetStatus,
      ID,

      // Start of RGANESA3 Changes
      zz_eopdate,
      zz_sopdate,
      zz_sld,
      zz_gbccnnumber,
      zz_orchangenum,
      waers,
      @Semantics.amount.currencyCode: 'waers'
      stprs,
      proc_type,
      mtart,
      // End of RGANESA3 Changes

      @ObjectModel.text.element: [ 'SimulationResult_Text' ]
      @UI.textArrangement: #TEXT_ONLY
      SimulationResult,
      SimulationIssues,
      SimulationId,
      _IssueCounterI.Issues_I_Count             as Issues_I_Count,
      _Simulation.LocalLastChangedAt            as LocalLastChangedAt,
      _Simulation.LocalCreatedAt                as LocalCreatedAt,
      @ObjectModel.text.element: [ 'LocalCreatedByU' ]
      _Simulation.LocalCreatedBy                as LocalCreatedBy,
      @ObjectModel.text.element: [ 'LocalLastChangedByU' ]
      _Simulation.LocalLastChangedBy            as LocalLastChangedBy,



      /*descriptions*/
      _MaterialText.maktx                       as MaterialText,
      _PlantText.name1                          as PlantText,
      _MStatText.mtstb                          as MStatText,
      _TMStatText.mtstb                         as TMStatText,
      _CSRHStatus_Text.csr_h_status_Text        as CSRHStatus_Text,
      _CSRIStatus_Text.csr_i_status_Text        as CSRIStatus_Text,
      _ChStRequestor_Text.UserName              as ChStRequestor_Text,
      _ChStProcessor_Text.UserName              as ChStProcessor_Text,
      _Simulation._SySu_Text.csr_sysu_ind_Text  as SimulationResult_Text,
      _Simulation._SySu_Text.SySuCriticality    as SimulationResult_Criticality,
      CsrHStatusCriticality,
      CsrIStatusCriticality,
      // TargetStatusCriticality,
      _Simulation._LocalCreatedByU.UserName     as LocalCreatedByU,
      _Simulation._LocalLastChangedByU.UserName as LocalLastChangedByU,

      /* Associations */
      _CSR_I_Relevant,
      _headerRequest     : redirected to zcjs_c_csr_head,
      _Relevant_ItemList : redirected to ZCJS_C_CSR_ITEM,
      _Simulation        : redirected to zcjs_c_csr_sim,
      _LogDisplay        : redirected to ZCJS_C_CSR_LOG_ITEM,

      _MaterialText,
      _PlantText,
      _MStatText,
      _TMStatText,
      _CSRHStatus_Text,
      _CSRIStatus_Text,
      _ChStRequestor_Text,
      _ChStProcessor_Text
}
