@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Global Parameters'
define root view entity ZCJS_I_CSR_PARAM
  as select from zdjs_csr_param as CSR_Parameters

  association [0..1] to ZCJS_R_USER_NAME_VH as _LocalCreatedByU     on $projection.LocalCreatedBy = _LocalCreatedByU.UserID
  association [0..1] to ZCJS_R_USER_NAME_VH as _LocalLastChangedByU on $projection.LocalLastChangedBy = _LocalLastChangedByU.UserID
{
  key id                    as ID,
      identifier            as Identifier,
      item                  as Item,
      sign                  as Sign,
      opti                  as Opti,
      parameter1            as Parameter1,
      parameter2            as Parameter2,
      parameter3            as Parameter3,
      parameter4            as Parameter4,
      parameter5            as Parameter5,
      identifier_desc       as IdentifierDesc,
      parameter_desc        as ParameterDesc,
      active                as Active,
      documentation         as Documentation,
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
      _LocalCreatedByU,
      _LocalLastChangedByU


}
