@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Notification Recipients'
define root view entity ZCJS_I_CSR_NOT_I
  as select from zdjs_csr_not_i as CSR_NotifRecipient

  association [1] to ZCJS_I_CSR_NOTIF     as _NotifHeader  on  $projection.ID        = _NotifHeader.ID
                                                           and $projection.Notiftype = _NotifHeader.Notiftype
  association [1] to ZCJS_R_CSR_NR_IND_VH as _NtNRInd_Text on  $projection.Recipienttype = _NtNRInd_Text.NotRTIndicator
{
  key id                    as ID,
  key notiftype             as Notiftype,
  key recipienttype         as Recipienttype,
  key log_item              as LogItem,
      recipientaddr         as Recipientaddr,
      @Semantics.user.createdBy: true
      local_created_by      as LocalCreatedBy,
      @Semantics.systemDateTime.createdAt: true
      local_created_at      as LocalCreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,

      /*Associations*/
      _NotifHeader,
      _NtNRInd_Text
}
