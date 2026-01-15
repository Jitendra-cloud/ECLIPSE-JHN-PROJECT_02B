@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true
define view entity ZCJS_R_CSR_NOTIF_VIS
  as select from zdjs_csr_head as Notif_Data_1
association [0..1] to ZCJS_I_CSR_NOTIF as _Notif_M on _Notif_M.ID = Notif_Data_1.id
and _Notif_M.Notiftype = 'M'
association [0..1] to ZCJS_I_CSR_NOTIF as _Notif_A on _Notif_A.ID = Notif_Data_1.id
and _Notif_A.Notiftype = 'A'
association [0..1] to ZCJS_I_CSR_NOTIF as _Notif_P on _Notif_P.ID = Notif_Data_1.id
and _Notif_P.Notiftype = 'P'
{
key Notif_Data_1.id as ID,
cast(
case coalesce(_Notif_M.Status,' ')
when ' ' then 'X'
else ' '
end
as boole_d ) as Visibility_M,

cast(
case coalesce(_Notif_A.Status,' ')
when ' ' then 'X'
else ' '
end
as boole_d ) as Visibility_A,

cast(
case coalesce(_Notif_P.Status,' ')
when ' ' then 'X'
else ' '
end
as boole_d ) as Visibility_P,
cast( '1' as zjs_de_grfn_criticality_color ) as Critical_Red,
cast( '2' as zjs_de_grfn_criticality_color ) as Critical_Yellow,
cast( '3' as zjs_de_grfn_criticality_color ) as Critical_Green
}

union

//select from zplm_d_csr_head as Notif_Data_2
select from zdjs_csr_head as Notif_Data_2
association [0..1] to ZCJS_I_CSR_NOTIF as _Notif_M on _Notif_M.ID = Notif_Data_2.id
and _Notif_M.Notiftype = 'M'
association [0..1] to ZCJS_I_CSR_NOTIF as _Notif_A on _Notif_A.ID = Notif_Data_2.id
and _Notif_A.Notiftype = 'A'
association [0..1] to ZCJS_I_CSR_NOTIF as _Notif_P on _Notif_P.ID = Notif_Data_2.id
and _Notif_P.Notiftype = 'P'
{
key Notif_Data_2.id as ID,
cast(
case coalesce(_Notif_M.Status,' ')
when ' ' then 'X'
else ' '
end
as boole_d ) as Visibility_M,

cast(
case coalesce(_Notif_A.Status,' ')
when ' ' then 'X'
else ' '
end
as boole_d ) as Visibility_A,

cast(
case coalesce(_Notif_P.Status,' ')
when ' ' then 'X'
else ' '
end
as boole_d ) as Visibility_P,
cast( '1' as zjs_de_grfn_criticality_color ) as Critical_Red,
cast( '2' as zjs_de_grfn_criticality_color ) as Critical_Yellow,
cast( '3' as zjs_de_grfn_criticality_color ) as Critical_Green
}
