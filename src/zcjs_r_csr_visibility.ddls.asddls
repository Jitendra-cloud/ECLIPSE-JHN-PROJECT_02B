@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Cockpit header data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
serviceQuality: #X,
sizeCategory: #S,
dataClass: #MIXED
}
define view entity ZCJS_R_CSR_VISIBILITY
  with parameters
    @Environment.systemField: #USER
    p_uname : syuname,
    @Environment.systemField: #SYSTEM_DATE
    p_today : zjs_de_datum

  as select from ZCJS_R_CSR_AUTH_DATA2( p_uname : $parameters.p_uname ,
                 p_today : $parameters.p_today )
{
  key Werks,
  key AccessIndicator,
      max( priority ) as priority
}
group by
  Werks,
  AccessIndicator
