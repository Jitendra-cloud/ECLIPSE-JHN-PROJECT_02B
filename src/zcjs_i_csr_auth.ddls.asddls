@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Role Based Access'
define root view entity zcjs_i_csr_auth
  as select from zdjs_csr_auth as CSR_Auth
  association [0..1] to zdjs_t001w           as _PlantText           on  $projection.Werks = _PlantText.werks
                                                                     and _PlantText.spras  = $session.system_language
  association [0..1] to ZCJS_R_CSR_AC_IND_VH as _AccInd_Text         on  $projection.AccessIndicator = _AccInd_Text.AccessIndicator
  association [0..1] to zdjs_agr_texts       as _Role_Text           on  $projection.Role = _Role_Text.agr_name
                                                                     and _Role_Text.spras = $session.system_language
  association [0..1] to ZCJS_R_USER_NAME_VH  as _LocalCreatedByU     on  $projection.LocalCreatedBy = _LocalCreatedByU.UserID
  association [0..1] to ZCJS_R_USER_NAME_VH  as _LocalLastChangedByU on  $projection.LocalLastChangedBy = _LocalLastChangedByU.UserID



{
  key werks                 as Werks,
  key access_indicator      as AccessIndicator,
  key role                  as Role,
      description           as Description,
      active                as Active,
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

      /*associations*/
      _PlantText,
      _Role_Text,
      _AccInd_Text,
      _LocalCreatedByU,
      _LocalLastChangedByU

}
