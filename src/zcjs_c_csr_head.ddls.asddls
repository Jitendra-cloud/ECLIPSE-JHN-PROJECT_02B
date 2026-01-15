@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for ZPLM_I_CSR_HEAD'
@ObjectModel.semanticKey : [ 'Csrnr']
@Search.searchable: true
define root view entity zcjs_c_csr_head
  provider contract transactional_query
  as projection on zcjs_i_csr_head
{
  key ID,
      Csrnr,
      Werks,

      @ObjectModel.text.element: [ 'InitIndicator_Text' ]
      @UI.textArrangement: #TEXT_ONLY
      InitIndicator,

      @ObjectModel.text.element: [ 'ModeIndicator_Text' ]
      @UI.textArrangement: #TEXT_ONLY
      ModeIndicator,

      @ObjectModel.text.element: [ 'UserID_Text' ]
      Assignee,

      @ObjectModel.text.element: [ 'CSRHStatus_Text' ]
      @UI.textArrangement: #TEXT_ONLY
      CsrHStatus,
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.7 }
      CsrComments,
      Issues,
      _IssueCounterH.Issues_H_Count               as Issues_H_Count,

      LocalLastChangedAt, //ETag
      LocalCreatedAt,
      @ObjectModel.text.element: [ 'LocalCreatedByU' ]
      LocalCreatedBy,
      @ObjectModel.text.element: [ 'LocalLastChangedByU' ]
      LocalLastChangedBy,

      /*descriptions*/
      _IniInd_Text.InitIndicator_Text             as InitIndicator_Text,
      _MoiInd_Text.ModeIndicator_Text             as ModeIndicator_Text,
      _PlantText.name1                            as PlantText,
      _CSRHStatus_Text.csr_h_status_Text          as CSRHStatus_Text,
      _UserID_Text.UserName                       as UserID_Text,
      _UserID_Text.UserID                         as AssigneeUser,

      _LocalCreatedByU.UserName                   as LocalCreatedByU,
      _LocalLastChangedByU.UserName               as LocalLastChangedByU,

      @ObjectModel.text.element: [ 'NotifMDTStatus_Text' ]
      @UI.textArrangement: #TEXT_ONLY
      _NotifMDT.Status                            as NotifMDTStatus,
      @ObjectModel.text.element: [ 'NotifASGStatus_Text' ]
      @UI.textArrangement: #TEXT_ONLY
      _NotifASG.Status                            as NotifASGStatus,
      @ObjectModel.text.element: [ 'NotifPURStatus_Text' ]
      @UI.textArrangement: #TEXT_ONLY
      _NotifPUR.Status                            as NotifPURStatus,

      _NotifMDT._NtStInd_Text.NotStIndicator_Text as NotifMDTStatus_Text,
      _NotifASG._NtStInd_Text.NotStIndicator_Text as NotifASGStatus_Text,
      _NotifPUR._NtStInd_Text.NotStIndicator_Text as NotifPURStatus_Text,

      _Notif_Vis.Visibility_M                     as Visibility_M,
      _Notif_Vis.Visibility_A                     as Visibility_A,
      _Notif_Vis.Visibility_P                     as Visibility_P,

      _Notif_Vis.Critical_Red                     as Critical_Red,
      _Notif_Vis.Critical_Yellow                  as Critical_Yellow,
      _Notif_Vis.Critical_Green                   as Critical_Green,

      /*associations*/
      _Item        : redirected to composition child ZCJS_C_CSR_ITEM,
      _Attachments : redirected to composition child ZCJS_C_CSR_ATTS,
      _Log         : redirected to composition child ZCJS_C_CSR_LOG,
      _LogDisplay  : redirected to ZCJS_C_CSR_LOG_ITEM_REQ,
      _CSR_Cockpit : redirected to ZCJS_C_CSR_CPIT2,
      _IniInd_Text,
      _MoiInd_Text,
      _PlantText,
      _NotifMDT    : redirected to ZCJS_C_CSR_NOTIF,
      _NotifASG    : redirected to ZCJS_C_CSR_NOTIF,
      _NotifPUR    : redirected to ZCJS_C_CSR_NOTIF,
      _Notif_Vis
}
