@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'User profile vs email Data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
serviceQuality: #X,
sizeCategory: #S,
dataClass: #MIXED
}
define view entity ZCJS_R_CSR_EMAIL_DATA
  as select distinct from zdjs_agr_users as s
  association [1]    to zcjs_i_csr_auth        as _roleAuth     on s.agr_name = _roleAuth.Role
  association [1]    to ZCJS_R_USER_NAME_VH    as _userLongName on s.uname = _userLongName.UserID
  association [0..1] to ZCJS_P_USER_ADDR_EMAIL as _userEmail    on _userEmail.bname = s.uname
{
  key _roleAuth.Werks           as Werks,
  key s.agr_name                as Role,
  key s.uname                   as UserID,
      _roleAuth.AccessIndicator as UserProfile,
      _userLongName.UserName    as UserLongName,
      _userEmail.smtp_addr      as UserEmail,

      _roleAuth,
      _userLongName,
      _userEmail
}
where
      _roleAuth.Active = 'X'
  and s.from_dat       <= $session.system_date
  and s.to_dat         >= $session.system_date
