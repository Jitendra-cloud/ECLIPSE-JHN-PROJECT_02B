@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR System Suggest Ind. Value Range'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['csr_sysu_ind']
define view entity ZCJS_R_CSR_SYSU_VH
  as select from ZCJS_R_CSR_SYSU_VR as csr_sysu_vh
{
      @UI.hidden: true
  key language,
      @UI.hidden: true
  key csr_sysu_ind,
      @UI.hidden: true
      Description,
      @EndUserText.label: 'System Suggest'
      @EndUserText.quickInfo: 'System Suggest based on rule checks'
      csr_sysu_ind_Text,
      @UI.hidden: true
      SySuCriticality
}
