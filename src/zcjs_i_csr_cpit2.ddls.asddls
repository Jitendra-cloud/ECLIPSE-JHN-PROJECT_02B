@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Part Status Change Update'
@ObjectModel.usageType:{
serviceQuality: #X,
sizeCategory: #S,
dataClass: #MIXED
}
define root view entity ZCJS_I_CSR_CPIT2
  as select from    zdjs_marc    as CSR_Cockpit
  // Start of change rganesa3
    inner join      zdjs_mara    as mara  on CSR_Cockpit.matnr = mara.matnr
    inner join      zdjs_t001k   as t001k on CSR_Cockpit.werks = t001k.bwkey
    inner join      zdjs_t001    as t001  on t001.bukrs = t001k.bukrs
    left outer join zdjs_mbew    as mbew  on  CSR_Cockpit.matnr = mbew.matnr
                                          and CSR_Cockpit.werks = mbew.bwkey
    left outer join zdjs_ta_marc as zmarc on  CSR_Cockpit.matnr = zmarc.matnr
                                          and CSR_Cockpit.werks = zmarc.werks
  //End of change by rganesan3

  association [0..1] to ZCJS_R_CSR_ITEM_COMB_DATA as _CSR_I_Relevant     on  CSR_Cockpit.matnr = _CSR_I_Relevant.Matnr
                                                                         and CSR_Cockpit.werks = _CSR_I_Relevant.Werks
  association [0..1] to ZCJS_I_CSR_SIM            as _Simulation         on  CSR_Cockpit.werks = _Simulation.Werks
                                                                         and CSR_Cockpit.matnr = _Simulation.Matnr
  association [0..1] to zcjs_r_csr_aggr_issue_i   as _IssueCounterI      on  $projection.ID    = _IssueCounterI.CsrID
                                                                         and $projection.matnr = _IssueCounterI.Matnr
  association [0..1] to zdjs_makt                 as _MaterialText       on  CSR_Cockpit.matnr   = _MaterialText.matnr
                                                                         and _MaterialText.spras = $session.system_language
  association [0..1] to zdjs_t001w                as _PlantText          on  CSR_Cockpit.werks = _PlantText.werks
                                                                         and _PlantText.spras  = $session.system_language
  association [0..1] to zdjs_t141t                as _MStatText          on  CSR_Cockpit.mmsta = _MStatText.mmsta
                                                                         and _MStatText.spras  = $session.system_language
  association [0..1] to zdjs_t141t                as _TMStatText         on  $projection.TargetStatus = _TMStatText.mmsta
                                                                         and _TMStatText.spras        = $session.system_language
  association [0..1] to ZCJS_R_CSR_STAT_H_VH      as _CSRHStatus_Text    on  $projection.CsrHStatus = _CSRHStatus_Text.csr_h_status
  association [0..1] to ZCJS_R_CSR_STAT_I_VH      as _CSRIStatus_Text    on  $projection.CsrIStatus = _CSRIStatus_Text.csr_i_status

  association [0..1] to ZCJS_R_USER_NAME_VH       as _ChStRequestor_Text on  $projection.ChStRequestor = _ChStRequestor_Text.UserID
  association [0..1] to ZCJS_R_USER_NAME_VH       as _ChStProcessor_Text on  $projection.ChStProcessor = _ChStProcessor_Text.UserID

  association [0..*] to zcjs_i_csr_head           as _headerRequest      on  $projection.ID = _headerRequest.ID
  association [0..*] to ZCJS_I_CSR_ITEM           as _Relevant_ItemList  on  $projection.ID = _Relevant_ItemList.CsrID

  association [0..*] to ZCJS_I_CSR_LOG_ITEM       as _LogDisplay         on  $projection.SimulationId = _LogDisplay.CsrID
                                                                         and $projection.matnr        = _LogDisplay.Matnr


  association [0..1] to ZCJS_R_CSR_VISIBILITY     as _visibility_mdt     on  $projection.werks               = _visibility_mdt.Werks
                                                                         and _visibility_mdt.AccessIndicator = 'MDT'

  association [0..1] to ZCJS_R_CSR_VISIBILITY     as _visibility_ext     on  $projection.werks               = _visibility_ext.Werks
                                                                         and _visibility_ext.AccessIndicator = 'EXT'

  association [0..1] to ZCJS_R_CSR_VISIBILITY     as _visibility_asg     on  $projection.werks               = _visibility_asg.Werks
                                                                         and _visibility_asg.AccessIndicator = 'ASG'

  association [0..1] to ZCJS_R_CSR_VISIBILITY     as _visibility_pur     on  $projection.werks               = _visibility_pur.Werks
                                                                         and _visibility_pur.AccessIndicator = 'PUR'

  association [0..1] to ZCJS_R_CSR_VISIBILITY     as _visibility_adm     on  $projection.werks               = _visibility_adm.Werks
                                                                         and _visibility_adm.AccessIndicator = 'ADM'
{
  key CSR_Cockpit.matnr                                   as matnr,
  key CSR_Cockpit.werks                                   as werks,
      CSR_Cockpit.mmsta                                   as mmsta,
      _CSR_I_Relevant._CSRItem.CsrComments                as CsrComments,

      case
      when _CSR_I_Relevant._CSRItem._Header.Csrnr is not null
      and _CSR_I_Relevant._CSRItem.CsrHStatus <> 'H6' //Closed
      and _CSR_I_Relevant._CSRItem.CsrHStatus <> 'H7' //Canceled
      and _CSR_I_Relevant._CSRItem.CsrHStatus <> 'H1' //New-Draft
      then _CSR_I_Relevant._CSRItem.CsrIStatus
      else cast( ' ' as abap.char( 1 ) )
      end                                                 as CsrIStatus,

      _CSR_I_Relevant._CSRItem._Header.Csrnr              as Csrnr,
      _CSR_I_Relevant._CSRItem.CsrID                      as ID,
      _CSR_I_Relevant._CSRItem._Header.LocalCreatedBy     as ChStRequestor,
      _CSR_I_Relevant._CSRItem._Header.LocalLastChangedBy as ChStProcessor,
      _CSR_I_Relevant._CSRItem._Header.CsrHStatus         as CsrHStatus,

      cast(
      case
      when _CSR_I_Relevant._CSRItem._Header.Csrnr is not null
      and _CSR_I_Relevant._CSRItem.CsrHStatus <> 'H6' //Closed
      and _CSR_I_Relevant._CSRItem.CsrHStatus <> 'H7' //Canceled
      and _CSR_I_Relevant._CSRItem.CsrHStatus <> 'H1' //New-Draft
      then 'X'
      else ' '
      end as boole_d
      )                                                   as ongoing_Change,

      case _CSR_I_Relevant._CSRItem._Header.CsrHStatus
      when 'H1' then 0 -- 'New' | 0: gray
      when 'H2' then 0 -- 'Open' | 0: gray
      when 'H3' then 3 -- 'Assigned | 3: green colour
      when 'H4' then 0 -- 'In Process | 0: gray
      when 'H5' then 0 -- 'Hold PO' | 0: gray
      when 'H6' then 0 -- 'Closed' | 0: gray
      when 'H7' then 0 -- 'Cancelled' | 0: gray
      when 'H8' then 2 -- 'On Hold' | 2: yellow colour
      else 0 -- 'nothing' | 0: unknown
      end                                                 as CsrHStatusCriticality,

      case _CSR_I_Relevant._CSRItem.CsrIStatus
      when 'I1' then 0 -- 'Open' | 0: gray
      when 'U1' then 3 -- 'Approved' | 3: green colour
      when 'U2' then 3 -- 'Retry' | 3: green colour
      when 'U3' then 1 -- 'Rejected' | 1: red colour
      when 'I2' then 2 -- 'In Process' | 2: yellow colour
      else 0 -- 'nothing' | 0: unknown
      end                                                 as CsrIStatusCriticality,

      _Simulation.TargetStatus                            as TargetStatus,
      _Simulation.SimulationResult                        as SimulationResult,
      _Simulation.Issues                                  as SimulationIssues,
      _Simulation.SimulationId                            as SimulationId,

      // case
      // when _Simulation.TargetStatus is not initial and _Simulation.SimulationResult = 'X' then 3 -- 'Suggested/Rules fulfilled | 3: green colour
      // when _Simulation.TargetStatus is not initial and _Simulation.SimulationResult <> 'X' then 1 -- 'Not Suggested/Rules failed' | 1: red colour
      // else 0 -- 'nothing' | 0: unknown
      // end as TargetStatusCriticality,

      //Start Added by Rishi
      CSR_Cockpit.beskz                                   as proc_type,
      mara.mtart                                          as mtart,
      zmarc.zz_eopdate,
      zmarc.zz_sopdate,
      zmarc.zz_sld,
      zmarc.zz_orchangenum,
      zmarc.zz_gbccnnumber,
      t001.waers,
      @Semantics.amount.currencyCode: 'waers'
      mbew.stprs,
      //End of Rishi CHange

      /*associations*/
      _CSR_I_Relevant,
      _headerRequest,
      _Relevant_ItemList,
      _Simulation,
      _IssueCounterI,
      _LogDisplay,

      _MaterialText,
      _PlantText,
      _MStatText,
      _TMStatText,
      _CSRHStatus_Text,
      _CSRIStatus_Text,
      _ChStRequestor_Text,
      _ChStProcessor_Text

}
where

  (
      ////MDT can see all materials for current plant
//       coalesce( _visibility_mdt( p_uname:$session.user, p_today:$session.user_date ).AccessIndicator, '') = 'MDT'
       coalesce( _visibility_mdt( p_uname: 'PPANDIT', p_today:$session.user_date ).AccessIndicator, '') = 'MDT'

    or
    // Requestors can see all materials for current plant
//       coalesce( _visibility_ext( p_uname:$session.user, p_today:$session.user_date ).AccessIndicator, '') = 'EXT'
       coalesce( _visibility_ext( p_uname: 'PPANDIT', p_today:$session.user_date ).AccessIndicator, '') = 'EXT'

    or
    // Admins can see all materials for current plant
    (
//       coalesce( _visibility_adm( p_uname:$session.user, p_today:$session.user_date ).AccessIndicator, '') = 'ADM'
       coalesce( _visibility_adm( p_uname: 'PPANDIT', p_today:$session.user_date ).AccessIndicator, '') = 'ADM'
    )
  )

  and

  (
       mara.mtart                                                                                          = 'ROH'
    or mara.mtart                                                                                          = 'FERT'
    or mara.mtart                                                                                          = 'HALB'
  );
