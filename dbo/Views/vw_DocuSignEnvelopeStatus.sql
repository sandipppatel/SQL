CREATE VIEW [dbo].[vw_DocuSignEnvelopeStatus]
AS
Select CASE WHEN [FromPortal] =1 Then 'Mobile App'
		  WHEN [FromPortal] =2 Then 'Career Portal'
		  ELSE 'NotMentioned' END [FromPortal]
		  ,DSM.StatusText as DocuSignEnvelopeStatus
 , count(1) Total  from [dbo].[DocuSignEnvelopeStatusTxn] DST WITH(NOLOCK) INNER JOIN DocuSignEnvelopeStatusMaster DSM WITH(NOLOCK) ON DSM.DocuSignEnvelopeStatusId = DST.DocuSignEnvelopeStatusId 
 group by [FromPortal], DSM.StatusText

GO

