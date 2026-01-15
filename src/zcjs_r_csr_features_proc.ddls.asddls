@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Item aggregation at header level'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
serviceQuality: #X,
sizeCategory: #S,
dataClass: #MIXED
}

define view entity zcjs_r_csr_features_proc
  as select from ZCJS_I_CSR_ITEM as T_Item
{
  key T_Item.CsrID         as CSRUUID,
      T_Item._Header.Csrnr as CSRNumber,
      sum(
      case
      when T_Item.CsrIStatus like 'U%' then 0
      else 1
      end )                as UserStatusErrors,
      sum(
      case
      coalesce(T_Item._Simulation.SimulationResult, '-')
      when '-' then 1
      else 0
      end )                as MissingSimulations,
      sum(
      case
      when T_Item.CsrIStatus like 'U%' then 0
      else 1
      end )
      +
      sum(
      case
      coalesce(T_Item._Simulation.SimulationResult, '-')
      when '-' then 1
      else 0
      end )                as TotalErrors
}
group by
  T_Item.CsrID,
  T_Item._Header.Csrnr
