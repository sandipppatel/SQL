
CREATE VIEW [dbo].[vw_CandidateDocuSignDocumentStatus]
AS
	
	
	Select CM.CandidateID , CM.Email, RM.RequirementID, RM.RequirementCode,  DSD.DocumentId,	DSD.DocumentName, DSS.StatusText as DocumentStatus from dbo.CandidateMaster CM WITH(NOLOCK) 
			INNER JOIN [dbo].[DocuSignClientTxn] DSC WITH(NOLOCK) ON CM.CandidateID = DSC.ClientUserID
			INNER JOIN [dbo].[RequirementMaster] RM WITH(NOLOCK) ON RM.RequirementID = DSC.RequirementID
			INNER JOIN [dbo].[DocuSignDocumentTxn] DSD WITH(NOLOCK) ON DSD.DocuSignid  = DSC.DocuSignid
			INNER JOIN [dbo].[DocuSignDocumentStatusTxn] DSDT WITH(NOLOCK) ON DSDT.DocuSignid  = DSC.DocuSignid AND DSDT.DocuSignDocumentTxnId = DSD.DocuSignDocumentTxnId
			INNER JOIN [dbo].[DocuSignDocumentStatusMaster] DSS WITH(NOLOCK) ON DSDT.DocuSignDocumentStatusId = DSS.DocuSignDocumentStatusId
			-------where  ClientUserID = 2077314    --------- for text

GO

