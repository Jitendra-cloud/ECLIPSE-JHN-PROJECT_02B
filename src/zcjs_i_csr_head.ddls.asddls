@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Change Status Request: Header'

define root view entity zcjs_i_csr_head
  as select from zdjs_csr_head as CSRequest

  composition [0..*] of ZCJS_I_CSR_ITEM       as _Item
  composition [0..*] of zcjs_i_csr_atts       as _Attachments
  composition [0..*] of ZCJS_I_CSR_LOG        as _Log
  association [0..*] to ZCJS_I_CSR_LOG_ITEM   as _LogDisplay          on  $projection.ID = _LogDisplay.CsrID

  association [0..1] to ZCJS_R_CSR_IN_IND_VH  as _IniInd_Text         on  $projection.InitIndicator = _IniInd_Text.InitIndicator
  association [0..1] to ZCJS_R_CSR_EX_IND_VH  as _MoiInd_Text         on  $projection.ModeIndicator = _MoiInd_Text.ModeIndicator

  association [0..1] to zdjs_t001w            as _PlantText           on  CSRequest.werks  = _PlantText.werks
                                                                      and _PlantText.spras = $session.system_language
  association [0..1] to ZCJS_R_CSR_STAT_H_VH  as _CSRHStatus_Text     on  $projection.CsrHStatus = _CSRHStatus_Text.csr_h_status
  association [0..1] to ZCJS_R_USER_NAME_VH   as _UserID_Text         on  $projection.Assignee = _UserID_Text.UserID

  association [0..1] to ZCJS_R_USER_NAME_VH   as _LocalCreatedByU     on  $projection.LocalCreatedBy = _LocalCreatedByU.UserID
  association [0..1] to ZCJS_R_USER_NAME_VH   as _LocalLastChangedByU on  $projection.LocalLastChangedBy = _LocalLastChangedByU.UserID

  association [0..1] to ZCJS_R_AGGR_ISSUE_H   as _IssueCounterH       on  $projection.ID = _IssueCounterH.CsrID

  association [0..*] to ZCJS_I_CSR_CPIT2      as _CSR_Cockpit         on  $projection.ID = _CSR_Cockpit.ID


  association [0..1] to ZCJS_I_CSR_NOTIF      as _NotifMDT            on  $projection.ID      = _NotifMDT.ID
                                                                      and _NotifMDT.Notiftype = 'M'
  association [0..1] to ZCJS_I_CSR_NOTIF      as _NotifASG            on  $projection.ID      = _NotifASG.ID
                                                                      and _NotifASG.Notiftype = 'A'
  association [0..1] to ZCJS_I_CSR_NOTIF      as _NotifPUR            on  $projection.ID      = _NotifPUR.ID
                                                                      and _NotifPUR.Notiftype = 'P'
  association [1]    to ZCJS_R_CSR_NOTIF_VIS     as _Notif_Vis        on  $projection.ID = _Notif_Vis.ID



  association [0..1] to ZCJS_R_CSR_VISIBILITY as _visibility_mdt      on  $projection.Werks               = _visibility_mdt.Werks
                                                                      and _visibility_mdt.AccessIndicator = 'MDT'
  association [0..1] to ZCJS_R_CSR_VISIBILITY as _visibility_ext      on  $projection.Werks               = _visibility_ext.Werks
                                                                      and _visibility_ext.AccessIndicator = 'EXT'
  association [0..1] to ZCJS_R_CSR_VISIBILITY as _visibility_asg      on  $projection.Werks               = _visibility_asg.Werks
                                                                      and _visibility_asg.AccessIndicator = 'ASG'
  association [0..1] to ZCJS_R_CSR_VISIBILITY as _visibility_pur      on  $projection.Werks               = _visibility_pur.Werks
                                                                      and _visibility_pur.AccessIndicator = 'PUR'
  association [0..1] to ZCJS_R_CSR_VISIBILITY as _visibility_adm      on  $projection.Werks               = _visibility_adm.Werks
                                                                      and _visibility_adm.AccessIndicator = 'ADM'


{
  key id                    as ID,
      csrnr                 as Csrnr,
      werks                 as Werks,
      init_indicator        as InitIndicator,
      mode_indicator        as ModeIndicator,
      assignee              as Assignee,
      csr_h_status          as CsrHStatus,
      csr_comments          as CsrComments,
      issues                as Issues,

      @Semantics.user.createdBy: true
      local_created_by      as LocalCreatedBy,
      @Semantics.systemDateTime.createdAt: true
      local_created_at      as LocalCreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt, //ETag
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,

      /*associations*/
      _Item,
      _Attachments,
      _CSR_Cockpit,
      _IssueCounterH,
      _IniInd_Text,
      _MoiInd_Text,
      _PlantText,
      _CSRHStatus_Text,
      _UserID_Text,
      _Log,
      _LogDisplay,
      _LocalCreatedByU,
      _LocalLastChangedByU,
      _NotifMDT,
      _NotifASG,
      _NotifPUR,
      _Notif_Vis

}
where
  //MDT sees all request for current plant except Draft Requests
  (
//        coalesce( _visibility_mdt( p_uname:$session.user, p_today:$session.user_date ).AccessIndicator, '') =  'MDT'
        coalesce( _visibility_mdt( p_uname: 'PPANDIT', p_today:$session.user_date ).AccessIndicator, '') =  'MDT'
    and csr_h_status                                                                                        <> 'H1'
  )

  or
  // Requestors can see their requests in that plant, all status
  (
//        coalesce( _visibility_ext( p_uname:$session.user, p_today:$session.user_date ).AccessIndicator, '') =  'EXT'
        coalesce( _visibility_ext( p_uname: 'PPANDIT', p_today:$session.user_date ).AccessIndicator, '') =  'EXT'
    and local_created_by                                                                                    = $session.user
  )

  or
  // Assignees can see assigned requests in that plant, all status
  (
//        coalesce( _visibility_asg( p_uname:$session.user, p_today:$session.user_date ).AccessIndicator, '') =  'ASG'
        coalesce( _visibility_asg( p_uname: 'PPANDIT', p_today:$session.user_date ).AccessIndicator, '') =  'ASG'
    and assignee                                                                                            = $session.user
  )

  or
  // Purchasing Team can see all request for current plant with status Hold PO
  (
//        coalesce( _visibility_pur( p_uname:$session.user, p_today:$session.user_date ).AccessIndicator, '') =  'PUR'
        coalesce( _visibility_pur( p_uname: 'PPANDIT', p_today:$session.user_date ).AccessIndicator, '') =  'PUR'
    // and csr_h_status <> 'H1'
    and csr_h_status                                                                                        =  'H4'
  )

  or
  // Admins can see all requests in that center, all status
  (
        coalesce( _visibility_adm( p_uname: 'PPANDIT', p_today:$session.user_date ).AccessIndicator, '') =  'ADM'
  );
