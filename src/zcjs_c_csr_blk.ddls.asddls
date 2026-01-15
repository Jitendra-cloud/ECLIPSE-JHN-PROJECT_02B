@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for ZPLM_I_CSR_BLK'
@Metadata.allowExtensions: true
define root view entity zcjs_c_csr_blk
  provider contract transactional_query
  as projection on ZCJS_I_CSR_BLK
{
      @ObjectModel.text.element: [ 'MStatText' ]
  key Mmsta,
      @ObjectModel.text.element: [ 'PlantText' ]
  key Werks,

      @ObjectModel.text.element: [ 'Text_Inquiry' ]
      @UI.textArrangement: #TEXT_ONLY
      Inquiry,
      @ObjectModel.text.element: [ 'Text_Quotation' ]
      @UI.textArrangement: #TEXT_ONLY
      Quotation,
      @ObjectModel.text.element: [ 'Text_SalesOrder' ]
      @UI.textArrangement: #TEXT_ONLY
      SalesOrder,
      @ObjectModel.text.element: [ 'Text_ProdProposal' ]
      @UI.textArrangement: #TEXT_ONLY
      ProdProposal,
      @ObjectModel.text.element: [ 'Text_SchedulingAgr' ]
      @UI.textArrangement: #TEXT_ONLY
      SchedulingAgr,
      @ObjectModel.text.element: [ 'Text_SchedulingAgrESA' ]
      @UI.textArrangement: #TEXT_ONLY
      SchedulingAgrESA,
      @ObjectModel.text.element: [ 'Text_ValueContract' ]
      @UI.textArrangement: #TEXT_ONLY
      ValueContract,
      @ObjectModel.text.element: [ 'Text_Contract' ]
      @UI.textArrangement: #TEXT_ONLY
      Contract,
      @ObjectModel.text.element: [ 'Text_Returns' ]
      @UI.textArrangement: #TEXT_ONLY
      Returns,
      @ObjectModel.text.element: [ 'Text_OrderWOCharge' ]
      @UI.textArrangement: #TEXT_ONLY
      OrderWOCharge,
      @ObjectModel.text.element: [ 'Text_FreeDelivery' ]
      @UI.textArrangement: #TEXT_ONLY
      FreeDelivery,
      @ObjectModel.text.element: [ 'Text_CreditMemoRequest' ]
      @UI.textArrangement: #TEXT_ONLY
      CreditMemoRequest,
      @ObjectModel.text.element: [ 'Text_DebitMemoReques' ]
      @UI.textArrangement: #TEXT_ONLY
      DebitMemoReques,
      @ObjectModel.text.element: [ 'Text_CreditMemo' ]
      @UI.textArrangement: #TEXT_ONLY
      CreditMemo,
      @ObjectModel.text.element: [ 'Text_DebitMemo' ]
      @UI.textArrangement: #TEXT_ONLY
      DebitMemo,
      @ObjectModel.text.element: [ 'Text_IndReqtsPlan' ]
      @UI.textArrangement: #TEXT_ONLY
      IndReqtsPlan,
      @ObjectModel.text.element: [ 'Text_AdditionalLogic1' ]
      @UI.textArrangement: #TEXT_ONLY
      AdditionalLogic1,
      @ObjectModel.text.element: [ 'Text_AdditionalLogic2' ]
      @UI.textArrangement: #TEXT_ONLY
      AdditionalLogic2,

      AllDocsFlag,
      @ObjectModel.text.element: [ 'BlockIndicatorText' ]
      @UI.textArrangement: #TEXT_ONLY
      BlockedInd,
      Active,
      CsrComments,
      LocalLastChangedAt,
      LocalCreatedAt,
      @ObjectModel.text.element: [ 'LocalCreatedByU' ]
      LocalCreatedBy,
      @ObjectModel.text.element: [ 'LocalLastChangedByU' ]
      LocalLastChangedBy,


      /*descriptions*/
      _MStatText.mtstb                                 as MStatText,
      _PlantText.name1                                 as PlantText,
      _BlkInd_Text.BlockIndicator_Text                 as BlockIndicatorText,
      _BlkInd_Crit.BlockIndCriticality                 as BlockIndCriticality,
      _BlkInd_Crit.ActiveCriticality                   as ActiveCriticality,

      _Crit_Inquiry.BooleanIndicatorAlt_Text           as Text_Inquiry,
      _Crit_Quotation.BooleanIndicatorAlt_Text         as Text_Quotation,
      _Crit_SalesOrder.BooleanIndicatorAlt_Text        as Text_SalesOrder,
      _Crit_ProdProposal.BooleanIndicatorAlt_Text      as Text_ProdProposal,
      _Crit_SchedulingAgr.BooleanIndicatorAlt_Text     as Text_SchedulingAgr,
      _Crit_SchedulingAgrESA.BooleanIndicatorAlt_Text  as Text_SchedulingAgrESA,
      _Crit_ValueContract.BooleanIndicatorAlt_Text     as Text_ValueContract,
      _Crit_Contract.BooleanIndicatorAlt_Text          as Text_Contract,
      _Crit_Returns.BooleanIndicatorAlt_Text           as Text_Returns,
      _Crit_OrderWOCharge.BooleanIndicatorAlt_Text     as Text_OrderWOCharge,
      _Crit_FreeDelivery.BooleanIndicatorAlt_Text      as Text_FreeDelivery,
      _Crit_CreditMemoRequest.BooleanIndicatorAlt_Text as Text_CreditMemoRequest,
      _Crit_DebitMemoReques.BooleanIndicatorAlt_Text   as Text_DebitMemoReques,
      _Crit_CreditMemo.BooleanIndicatorAlt_Text        as Text_CreditMemo,
      _Crit_DebitMemo.BooleanIndicatorAlt_Text         as Text_DebitMemo,
      _Crit_IndReqtsPlan.BooleanIndicatorAlt_Text      as Text_IndReqtsPlan,
      _Crit_AdditionalLogic1.BooleanIndicatorAlt_Text  as Text_AdditionalLogic1,
      _Crit_AdditionalLogic2.BooleanIndicatorAlt_Text  as Text_AdditionalLogic2,

      _Crit_Inquiry.BlockIndCriticality                as Crit_Inquiry,
      _Crit_Quotation.BlockIndCriticality              as Crit_Quotation,
      _Crit_SalesOrder.BlockIndCriticality             as Crit_SalesOrder,
      _Crit_ProdProposal.BlockIndCriticality           as Crit_ProdProposal,
      _Crit_SchedulingAgr.BlockIndCriticality          as Crit_SchedulingAgr,
      _Crit_SchedulingAgrESA.BlockIndCriticality       as Crit_SchedulingAgrESA,
      _Crit_ValueContract.BlockIndCriticality          as Crit_ValueContract,
      _Crit_Contract.BlockIndCriticality               as Crit_Contract,
      _Crit_Returns.BlockIndCriticality                as Crit_Returns,
      _Crit_OrderWOCharge.BlockIndCriticality          as Crit_OrderWOCharge,
      _Crit_FreeDelivery.BlockIndCriticality           as Crit_FreeDelivery,
      _Crit_CreditMemoRequest.BlockIndCriticality      as Crit_CreditMemoRequest,
      _Crit_DebitMemoReques.BlockIndCriticality        as Crit_DebitMemoReques,
      _Crit_CreditMemo.BlockIndCriticality             as Crit_CreditMemo,
      _Crit_DebitMemo.BlockIndCriticality              as Crit_DebitMemo,
      _Crit_IndReqtsPlan.BlockIndCriticality           as Crit_IndReqtsPlan,
      _Crit_AdditionalLogic1.BlockIndCriticality       as Crit_AdditionalLogic1,
      _Crit_AdditionalLogic2.BlockIndCriticality       as Crit_AdditionalLogic2,

      _LocalCreatedByU.UserName                        as LocalCreatedByU,
      _LocalLastChangedByU.UserName                    as LocalLastChangedByU
}
