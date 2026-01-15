@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: SO Blocking Config.'
define root view entity ZCJS_I_CSR_BLK
  as select from zdjs_csr_blk as CSR_SO_Block

  association [0..1] to zdjs_t141t                    as _MStatText              on  $projection.Mmsta = _MStatText.mmsta
                                                                                 and _MStatText.spras  = $session.system_language
  association [0..1] to zdjs_t001w                    as _PlantText              on  $projection.Werks = _PlantText.werks
                                                                                 and _PlantText.spras  = $session.system_language
  association [0..1] to ZCJS_R_USER_NAME_VH           as _LocalCreatedByU        on  $projection.LocalCreatedBy = _LocalCreatedByU.UserID
  association [0..1] to ZCJS_R_USER_NAME_VH           as _LocalLastChangedByU    on  $projection.LocalLastChangedBy = _LocalLastChangedByU.UserID

  association [0..1] to ZCJS_R_CSR_BL_IND_VH          as _BlkInd_Text            on  $projection.BlockedInd = _BlkInd_Text.BlockIndicator

  association [0..1] to ZCJS_R_CSR_BO_IND_CRITICALITY as _BlkInd_Crit            on  _BlkInd_Crit.BooleanIndicator = 'X'
                                                                                 and $projection.BlockedInd        = _BlkInd_Crit.MsgType
                                                                                 and $projection.Active            = _BlkInd_Crit.Active

  association [0..1] to ZCJS_R_CSR_BO_IND_CRITICALITY as _Crit_Inquiry           on  $projection.Inquiry    = _Crit_Inquiry.BooleanIndicator
                                                                                 and $projection.BlockedInd = _Crit_Inquiry.MsgType
                                                                                 and $projection.Active     = _Crit_Inquiry.Active

  association [0..1] to ZCJS_R_CSR_BO_IND_CRITICALITY as _Crit_Quotation         on  $projection.Quotation  = _Crit_Quotation.BooleanIndicator
                                                                                 and $projection.BlockedInd = _Crit_Quotation.MsgType
                                                                                 and $projection.Active     = _Crit_Quotation.Active

  association [0..1] to ZCJS_R_CSR_BO_IND_CRITICALITY as _Crit_SalesOrder        on  $projection.SalesOrder = _Crit_SalesOrder.BooleanIndicator
                                                                                 and $projection.BlockedInd = _Crit_SalesOrder.MsgType
                                                                                 and $projection.Active     = _Crit_SalesOrder.Active

  association [0..1] to ZCJS_R_CSR_BO_IND_CRITICALITY as _Crit_ProdProposal      on  $projection.ProdProposal = _Crit_ProdProposal.BooleanIndicator
                                                                                 and $projection.BlockedInd   = _Crit_ProdProposal.MsgType
                                                                                 and $projection.Active       = _Crit_ProdProposal.Active

  association [0..1] to ZCJS_R_CSR_BO_IND_CRITICALITY as _Crit_SchedulingAgr     on  $projection.SchedulingAgr = _Crit_SchedulingAgr.BooleanIndicator
                                                                                 and $projection.BlockedInd    = _Crit_SchedulingAgr.MsgType
                                                                                 and $projection.Active        = _Crit_SchedulingAgr.Active

  association [0..1] to ZCJS_R_CSR_BO_IND_CRITICALITY as _Crit_SchedulingAgrESA  on  $projection.SchedulingAgrESA = _Crit_SchedulingAgrESA.BooleanIndicator
                                                                                 and $projection.BlockedInd       = _Crit_SchedulingAgrESA.MsgType
                                                                                 and $projection.Active           = _Crit_SchedulingAgrESA.Active

  association [0..1] to ZCJS_R_CSR_BO_IND_CRITICALITY as _Crit_ValueContract     on  $projection.ValueContract = _Crit_ValueContract.BooleanIndicator
                                                                                 and $projection.BlockedInd    = _Crit_ValueContract.MsgType
                                                                                 and $projection.Active        = _Crit_ValueContract.Active

  association [0..1] to ZCJS_R_CSR_BO_IND_CRITICALITY as _Crit_Contract          on  $projection.Contract   = _Crit_Contract.BooleanIndicator
                                                                                 and $projection.BlockedInd = _Crit_Contract.MsgType
                                                                                 and $projection.Active     = _Crit_Contract.Active

  association [0..1] to ZCJS_R_CSR_BO_IND_CRITICALITY as _Crit_Returns           on  $projection.Returns    = _Crit_Returns.BooleanIndicator
                                                                                 and $projection.BlockedInd = _Crit_Returns.MsgType
                                                                                 and $projection.Active     = _Crit_Returns.Active

  association [0..1] to ZCJS_R_CSR_BO_IND_CRITICALITY as _Crit_OrderWOCharge     on  $projection.OrderWOCharge = _Crit_OrderWOCharge.BooleanIndicator
                                                                                 and $projection.BlockedInd    = _Crit_OrderWOCharge.MsgType
                                                                                 and $projection.Active        = _Crit_OrderWOCharge.Active

  association [0..1] to ZCJS_R_CSR_BO_IND_CRITICALITY as _Crit_FreeDelivery      on  $projection.FreeDelivery = _Crit_FreeDelivery.BooleanIndicator
                                                                                 and $projection.BlockedInd   = _Crit_FreeDelivery.MsgType
                                                                                 and $projection.Active       = _Crit_FreeDelivery.Active

  association [0..1] to ZCJS_R_CSR_BO_IND_CRITICALITY as _Crit_CreditMemoRequest on  $projection.CreditMemoRequest = _Crit_CreditMemoRequest.BooleanIndicator
                                                                                 and $projection.BlockedInd        = _Crit_CreditMemoRequest.MsgType
                                                                                 and $projection.Active            = _Crit_CreditMemoRequest.Active

  association [0..1] to ZCJS_R_CSR_BO_IND_CRITICALITY as _Crit_DebitMemoReques   on  $projection.DebitMemoReques = _Crit_DebitMemoReques.BooleanIndicator
                                                                                 and $projection.BlockedInd      = _Crit_DebitMemoReques.MsgType
                                                                                 and $projection.Active          = _Crit_DebitMemoReques.Active

  association [0..1] to ZCJS_R_CSR_BO_IND_CRITICALITY as _Crit_CreditMemo        on  $projection.CreditMemo = _Crit_CreditMemo.BooleanIndicator
                                                                                 and $projection.BlockedInd = _Crit_CreditMemo.MsgType
                                                                                 and $projection.Active     = _Crit_CreditMemo.Active

  association [0..1] to ZCJS_R_CSR_BO_IND_CRITICALITY as _Crit_DebitMemo         on  $projection.DebitMemo  = _Crit_DebitMemo.BooleanIndicator
                                                                                 and $projection.BlockedInd = _Crit_DebitMemo.MsgType
                                                                                 and $projection.Active     = _Crit_DebitMemo.Active

  association [0..1] to ZCJS_R_CSR_BO_IND_CRITICALITY as _Crit_IndReqtsPlan      on  $projection.IndReqtsPlan = _Crit_IndReqtsPlan.BooleanIndicator
                                                                                 and $projection.BlockedInd   = _Crit_IndReqtsPlan.MsgType
                                                                                 and $projection.Active       = _Crit_IndReqtsPlan.Active

  association [0..1] to ZCJS_R_CSR_BO_IND_CRITICALITY as _Crit_AdditionalLogic1  on  $projection.AdditionalLogic1 = _Crit_AdditionalLogic1.BooleanIndicator
                                                                                 and $projection.BlockedInd       = _Crit_AdditionalLogic1.MsgType
                                                                                 and $projection.Active           = _Crit_AdditionalLogic1.Active

  association [0..1] to ZCJS_R_CSR_BO_IND_CRITICALITY as _Crit_AdditionalLogic2  on  $projection.AdditionalLogic2 = _Crit_AdditionalLogic2.BooleanIndicator
                                                                                 and $projection.BlockedInd       = _Crit_AdditionalLogic2.MsgType
                                                                                 and $projection.Active           = _Crit_AdditionalLogic2.Active

{
  key mmsta                 as Mmsta,
  key werks                 as Werks,

      inquiry               as Inquiry,
      quotation             as Quotation,
      salesorder            as SalesOrder,
      prodproposal          as ProdProposal,
      schedulingagr         as SchedulingAgr,
      schedulingagresa      as SchedulingAgrESA,
      valuecontract         as ValueContract,
      contract              as Contract,
      returns               as Returns,
      orderwocharge         as OrderWOCharge,
      freedelivery          as FreeDelivery,
      creditmemorequest     as CreditMemoRequest,
      debitmemoreques       as DebitMemoReques,
      creditmemo            as CreditMemo,
      debitmemo             as DebitMemo,
      indreqtsplan          as IndReqtsPlan,
      additionallogic1      as AdditionalLogic1,
      additionallogic2      as AdditionalLogic2,

      all_docs_flag         as AllDocsFlag,
      all_plants_flag       as AllPlantsFlag,
      blocked_ind           as BlockedInd,
      active                as Active,
      csr_comments          as CsrComments,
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
      _MStatText,
      _PlantText,
      _BlkInd_Text,
      _BlkInd_Crit,

      _Crit_Inquiry,
      _Crit_Quotation,
      _Crit_SalesOrder,
      _Crit_ProdProposal,
      _Crit_SchedulingAgr,
      _Crit_SchedulingAgrESA,
      _Crit_ValueContract,
      _Crit_Contract,
      _Crit_Returns,
      _Crit_OrderWOCharge,
      _Crit_FreeDelivery,
      _Crit_CreditMemoRequest,
      _Crit_DebitMemoReques,
      _Crit_CreditMemo,
      _Crit_DebitMemo,
      _Crit_IndReqtsPlan,
      _Crit_AdditionalLogic1,
      _Crit_AdditionalLogic2,

      _LocalCreatedByU,
      _LocalLastChangedByU
}
