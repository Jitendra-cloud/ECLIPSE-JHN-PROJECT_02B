@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR System Suggest Ind. Value Range'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #TEXT
@ObjectModel.semanticKey: ['csr_sysu_ind']
define view entity ZCJS_R_CSR_SYSU_VR
  as select from ZCJS_R_DDCDS_CUST_DOM_VALUE_T(
                 p_domain_name:'ZPLM_DO_SYSU_IND'
                 ) as csr_msgty_vh
{
      @UI.hidden: true
  key value_position,
      @UI.hidden: true
      @Semantics.language: true
  key language,
      @ObjectModel.text.element: [ 'csr_sysu_ind_Text' ]
      @UI.textArrangement: #TEXT_ONLY
  key cast( value_low as abap.char( 1 ) )                              as csr_sysu_ind,
      @EndUserText.label: 'System Suggest'
      @EndUserText.quickInfo: 'System Suggest based on rule checks'
      text                                                               as csr_sysu_ind_Text,
      @UI.hidden: true
      concat_with_space( value_low, concat_with_space('-', text, 1) , 1) as Description,
      @UI.hidden: true
      case $projection.csr_sysu_ind
      when 'Y' then 3 -- 'Suggested' | 3: green colour
      when 'N' then 1 -- 'Not Suggested' | 1: red colour
      when 'C' then 2 -- 'Check' | 2: Yellow colour
      else 0 -- 'initial/unknown' | 0: unknown
      end                                                                as SySuCriticality
}
