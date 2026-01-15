@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: User profiles with Plant'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
serviceQuality: #X,
sizeCategory: #S,
dataClass: #MIXED
}
define view entity ZCJS_R_CSR_AUTH_DATA3
  as select from zcjs_i_csr_auth
  association [0..1] to zdjs_agr_users as _rolesU on $projection.Role = _rolesU.agr_name
{
  key Werks,
  key AccessIndicator,
  key Role,
      case AccessIndicator
      when 'MDT' then '1' //Master Data Team: Full access
      when 'ASG' then '2' //Assignee: Process CSR assigned
      when 'EXT' then '3' //EXT: External Requestor: Iniciate Request
      else '4' //Dummy.. Purchasing, Support
      end as priority
}
where
      Active           = 'X'
  and _rolesU.uname    is not null
  //  and _rolesU.uname    = $session.user
  and _rolesU.uname    = 'PPANDIT'
  and _rolesU.from_dat <= $session.system_date
  and _rolesU.to_dat   >= $session.system_date;
