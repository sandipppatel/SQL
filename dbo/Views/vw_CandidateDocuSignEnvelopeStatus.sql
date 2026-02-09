

CREATE VIEW [dbo].[vw_CandidateDocuSignEnvelopeStatus]
AS
	
	
	Select CM.CandidateID , CM.Email, RM.RequirementID, RM.RequirementCode, DSE.LastUpdatedDate, DSESM.StatusText as EnvelopeStatus
	,CASE WHEN [FromPortal] =1 Then 'Mobile App'
		  WHEN [FromPortal] =2 Then 'Career Portal'
		  ELSE 'NotMentioned' END [FromPortal]
	 from dbo.CandidateMaster CM WITH(NOLOCK) 
			INNER JOIN [dbo].[DocuSignClientTxn] DSC WITH(NOLOCK) ON CM.CandidateID = DSC.ClientUserID
			INNER JOIN [dbo].[RequirementMaster] RM WITH(NOLOCK) ON RM.RequirementID = DSC.RequirementID
			INNER JOIN [dbo].[DocuSignEnvelopeStatusTxn] DSE WITH(NOLOCK) ON DSE.DocuSignid  = DSC.DocuSignid 
			INNER JOIN [dbo].[DocuSignEnvelopeStatusMaster] DSESM WITH(NOLOCK) ON DSESM.DocuSignEnvelopeStatusId = DSE.DocuSignEnvelopeStatusId
			 
			------where  ClientUserID = 2077314

GO

