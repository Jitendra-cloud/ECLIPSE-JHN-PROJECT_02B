@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Change Status Request: Item (Projection)'
@Metadata.allowExtensions: true
@ObjectModel.semanticKey : ['CsrID', 'Matnr']
@Search.searchable: true
define view entity ZCJS_C_CSR_ITEM
  as projection on ZCJS_I_CSR_ITEM
{
  key CsrID,
  key Matnr,
      @ObjectModel.text.element: [ 'CMStatText' ]
      CurrentStatus,
      @ObjectModel.text.element: [ 'TMStatText' ]
      TargetStatus,
      @ObjectModel.text.element: [ 'CSRIStatus_Text' ]
      @UI.textArrangement: #TEXT_ONLY
      CsrIStatus,
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.7 }
      CsrComments,

      LocalLastChangedAt, //ETag


      /*calculated read-only fields*/
      @ObjectModel.text.element: [ 'SimulationResult_Text' ]
      @UI.textArrangement: #TEXT_ONLY
      _Simulation.SimulationResult             as SimulationResult,
      _Simulation.Issues                       as SimulationIssues,
      _IssueCounterI.Issues_I_Count            as Issues_I_Count,
      _Simulation._SySu_Text.csr_sysu_ind_Text as SimulationResult_Text,
      _Simulation._SySu_Text.SySuCriticality   as SimulationResult_Criticality,

      /*descriptions*/
      _Header.Csrnr                            as Csrnr,
      _MaterialText.maktx                      as MaterialText,
      _CMStatText.mtstb                        as CMStatText,
      _TMStatText.mtstb                        as TMStatText,
      _CSRIStatus_Text.csr_i_status_Text       as CSRIStatus_Text,

      _Header.Werks                            as Plant,


      /*associations*/
      _Header     : redirected to parent zcjs_c_csr_head,
      _Simulation : redirected to zcjs_c_csr_sim,
      _LogDisplay : redirected to ZCJS_C_CSR_LOG_ITEM,

      /* Associations for Descriptions */
      _MaterialText,
      _CMStatText,
      _TMStatText,
      _CSRIStatus_Text

}
