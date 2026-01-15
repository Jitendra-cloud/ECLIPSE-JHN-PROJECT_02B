@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Profiles assigned to current user'
define root view entity ZCJS_I_CSR_CURRENTU
  as select from ZCJS_R_CSR_AUTH_DATA3
  association [0..1] to zdjs_t001w           as _PlantText   on  $projection.Werks = _PlantText.werks
                                                             and _PlantText.spras  = $session.system_language
  association [0..1] to ZCJS_R_CSR_AC_IND_VH as _AccInd_Text on  $projection.AccessIndicator = _AccInd_Text.AccessIndicator
  association [0..1] to zdjs_agr_texts       as _Role_Text   on  $projection.Role = _Role_Text.agr_name
                                                             and _Role_Text.spras = $session.system_language
{
  key Werks,
  key AccessIndicator,
  key Role,

      /*associations*/
      _PlantText,
      _Role_Text,
      _AccInd_Text
}
