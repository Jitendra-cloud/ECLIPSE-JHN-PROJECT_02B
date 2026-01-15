@EndUserText.label: 'CSR: Assignee parameter'
define root abstract entity ZCJS_B_CSR_ASSIGNEE
{
    @UI.hidden : true
    @UI.defaultValue: #( 'ELEMENT_OF_REFERENCED_ENTITY: Werks' )
    Werks : werks_d;
    
    @EndUserText.label: 'Assignee'
    @Consumption.valueHelpDefinition: [{ entity: { name: 'ZCJS_R_CSR_ASSIG_VH', element: 'UserID' }, additionalBinding: [{ usage: #FILTER, localElement: 'Werks', element: 'Werks' }] }]
    assignee : usnam;
}
