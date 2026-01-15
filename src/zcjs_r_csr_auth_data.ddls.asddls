@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: User profiles'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
serviceQuality: #X,
sizeCategory: #S,
dataClass: #MIXED
}
define view entity zcjs_r_csr_auth_data
  with parameters
    @Environment.systemField: #USER
    p_uname : syuname,
    @Environment.systemField: #SYSTEM_DATE
    p_today : zjs_de_datum,
    p_Werks : werks_d


  as select from zcjs_i_csr_auth
  association [0..1] to zdjs_agr_users as _rolesU on  $projection.Role = _rolesU.agr_name
                                                  and _rolesU.uname    = $parameters.p_uname
                                                  and _rolesU.from_dat <= $parameters.p_today
                                                  and _rolesU.to_dat   >= $parameters.p_today
{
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
      Active        = 'X'
  and Werks         = $parameters.p_Werks
  and _rolesU.uname is not null;
