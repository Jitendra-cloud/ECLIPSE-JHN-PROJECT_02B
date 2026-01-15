@EndUserText.label: 'CSR: Target Status parameter'
define root abstract entity zcjs_b_csr_target_stat
{
  @EndUserText.label : 'Target Status'
  @UI.selectionField : [{ position: 70 }]
  @UI.lineItem  : [ { position: 70 , importance: #MEDIUM } ]
  @Consumption.valueHelpDefinition: [ { entity: { name: 'ZCJS_R_CSR_MMSTA_VH', element: 'mmsta' } }]
  target_status : zjs_de_matstatus;
}
