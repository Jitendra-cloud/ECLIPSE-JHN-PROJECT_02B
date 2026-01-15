@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Attachments (Projection)'
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'CsrId' , 'AttachId' ]
define view entity ZCJS_C_CSR_ATTS
  as projection on zcjs_i_csr_atts
{
  key CsrId,
  key AttachId,
      AttComments,
      Attachment,
      Mimetype,
      Filename,
      LocalLastChangedAt,

      /* Associations */
      _CSRequest : redirected to parent zcjs_c_csr_head
}
