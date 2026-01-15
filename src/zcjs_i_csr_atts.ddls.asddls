@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CSR: Attachments'
@Metadata.ignorePropagatedAnnotations: true
define view entity zcjs_i_csr_atts
  as select from zdjs_csr_atts
  association to parent zcjs_i_csr_head as _CSRequest on $projection.CsrId = _CSRequest.ID
{
  key csr_id                as CsrId,
  key attach_id             as AttachId,
      att_comments          as AttComments,
      @Semantics.largeObject : { mimeType: 'Mimetype' , fileName: 'Filename' , contentDispositionPreference: #INLINE }
      attachment            as Attachment,
      @Semantics.mimeType: true
      mimetype              as Mimetype,
      filename              as Filename,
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

      /*Associations*/
      _CSRequest
}
