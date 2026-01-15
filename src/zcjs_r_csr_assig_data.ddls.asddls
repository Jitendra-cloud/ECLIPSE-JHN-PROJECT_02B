@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Assignee VH Interm. Data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zcjs_r_csr_assig_data
  as select from zdjs_agr_users as s
  association [1] to zcjs_i_csr_auth     as _roleAuth     on s.agr_name = _roleAuth.Role
  association [1] to ZCJS_R_USER_NAME_VH as _userLongName on s.uname = _userLongName.UserID
{
  key _roleAuth.Werks        as Werks,
  key s.agr_name             as Role,
  key s.uname                as UserID,
      _userLongName.UserName as UserLongName,

      _roleAuth,
      _userLongName

}
where
      _roleAuth.Active          = 'X'
  and _roleAuth.AccessIndicator = 'ASG'
  and s.from_dat                <= $session.system_date
  and s.to_dat                  >= $session.system_date
