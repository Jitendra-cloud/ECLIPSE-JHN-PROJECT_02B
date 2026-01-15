@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Notification'
define root view entity ZCJS_I_CSR_NOTIF
  as select from zdjs_csr_notif as CSR_Notification

  association [0..*] to ZCJS_I_CSR_NOT_I     as _Recipients   on  $projection.ID        = _Recipients.ID
                                                              and $projection.Notiftype = _Recipients.Notiftype
  association [1]    to ZCJS_R_CSR_NS_IND_VH as _NtStInd_Text on  $projection.Status = _NtStInd_Text.NotStIndicator
{
  key id                    as ID,
  key notiftype             as Notiftype,
      status                as Status,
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
      _Recipients,
      _NtStInd_Text
}
