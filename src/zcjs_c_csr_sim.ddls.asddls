@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Change Simulation (Projection)'
@Metadata.allowExtensions: true
define root view entity zcjs_c_csr_sim
  provider contract transactional_query
  as projection on ZCJS_I_CSR_SIM
{
  key Matnr,
  key Werks,
      CurrentStatus,
      TargetStatus,
      SimulationId,
      @ObjectModel.text.element: [ 'SySu_Ind_Text' ]
      @UI.textArrangement: #TEXT_ONLY
      SimulationResult,
      LocalLastChangedAt,

      /*descriptions*/
      _SySu_Text.csr_sysu_ind_Text as SySu_Ind_Text,
      _SySu_Text.SySuCriticality   as SySuCriticality,

      /*associations*/
      _LogDisplay : redirected to ZCJS_C_CSR_LOG_ITEM,
      _SySu_Text
}
