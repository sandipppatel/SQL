
CREATE PROCEDURE [Beta_usp_GetEmailToCandidate]
-- =============================================
-- Author       : Sweta rana
-- Create date  : 20-11-2018
-- Description  : get GetEmailToCandidate by Id to genrate EmailToCandidateSend template
-- 	Parameters	: Exec [Beta_usp_GetEmailToCandidate] 1, 8431189
-- =============================================
--Change history 
--sr no     Name                DAte                     Change 
--1      Sunil Jadhav        07 April 2025             Changed Union to Union All for performance tuniing 
-- =============================================
	-- Add the parameters for the stored procedure here
	--DECLARE
	@CompanyID tinyint=0,
	@EmailToCandidateID INT= 0
    
AS
BEGIN

	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;


	 SELECT erm.EmailToCandidateID
			,erm.FromEmailID
			,FromEmail=fm.Email
			,erm.EmailTo			
			,erm.EmailSubject
			,erm.EmailBody
			,erm.EmailSentDate
			,erm.EmailSentTypeID		
			,erm.RequirementID
			,isnull(cc.CCTo,'' ) as CCTo
			,isnull(bcc.BCCTo,'') as BCCTo
			,EmailForward= CAST('<b>To:</b>' as varchar)+ CAST(ISNULL(erm.EmailTo,'') as varchar(max))+ CAST('<br/><b>From:</b>' as varchar)+ CAST(ISNULL(fm.Email,'') as varchar)+ CAST('<br/><b>Sent:</b>' as varchar)+ CAST(ISNULL(erm.EmailSentDate,'') as varchar)+ CAST('<br/>' as varchar)			
	from EmailToCandidate erm WITH (NOLOCK)
	left join EmailToCandidateBCC bcc WITH (NOLOCK) on bcc.EmailToCandidateID = erm.EmailToCandidateID
	left join EmailToCandidateCC cc WITH (NOLOCK) on cc.EmailToCandidateID = erm.EmailToCandidateID
	left join FromEmailMaster fm WITH (NOLOCK) on erm.FromEmailID=fm.FromEmailID
	where erm.EmailToCandidateID=@EmailToCandidateID
	AND erm.CompanyID=@CompanyID

	UNION ALL

	SELECT erm.EmailToCandidateID
			,erm.FromEmailID
			,FromEmail=fm.Email
			,erm.EmailTo			
			,erm.EmailSubject
			,erm.EmailBody
			,erm.EmailSentDate
			,erm.EmailSentTypeID		
			,erm.RequirementID
			,isnull(cc.CCTo,'' ) as CCTo
			,isnull(bcc.BCCTo,'') as BCCTo
			,EmailForward= CAST('<b>To:</b>' as varchar)+ CAST(ISNULL(erm.EmailTo,'') as varchar(max))+ CAST('<br/><b>From:</b>' as varchar)+ CAST(ISNULL(fm.Email,'') as varchar)+ CAST('<br/><b>Sent:</b>' as varchar)+ CAST(ISNULL(erm.EmailSentDate,'') as varchar)+ CAST('<br/>' as varchar)
			
	from ArchiveDBData.Sourcepros.EmailToCandidate erm WITH (NOLOCK)
	left join ArchiveDBData.Sourcepros.EmailToCandidateBCC bcc WITH (NOLOCK) on bcc.EmailToCandidateID = erm.EmailToCandidateID
	left join ArchiveDBData.Sourcepros.EmailToCandidateCC cc WITH (NOLOCK) on cc.EmailToCandidateID = erm.EmailToCandidateID
	left join FromEmailMaster fm WITH (NOLOCK) on erm.FromEmailID=fm.FromEmailID
	where erm.EmailToCandidateID=@EmailToCandidateID
	AND erm.CompanyID=@CompanyID
	

	
	SELECT TOP 1 c.EmailReceiveFromSvcID					 
				from EmailSendReceiveTxn c WITH (NOLOCK)
				INNER JOIN EmailToCandidateTxn ETCT WITH(NOLOCK) ON ETCT.EmailToCandidateTxnID = C.EmailToCandidateTxnID 
					where ETCT.EmailToCandidateID = @EmailToCandidateID	
					AND ETCT.CompanyID=@CompanyID

		UNION

		SELECT TOP 1 c.EmailReceiveFromSvcID					 
				from ArchiveDBData.Sourcepros.EmailSendReceiveTxn c WITH (NOLOCK)
				INNER JOIN ArchiveDBData.Sourcepros.EmailToCandidateTxn ETCT WITH(NOLOCK) ON ETCT.EmailToCandidateTxnID = C.EmailToCandidateTxnID 
					where ETCT.EmailToCandidateID = @EmailToCandidateID	
					AND ETCT.CompanyID=@CompanyID

	

    SELECT c.EmailToCandidateAttachmentID
					,c.EmailToCandidateID
					,c.AttachmentName
					,c.DocumentExtension
					,c.DocumentType
					,c.CreatedModifiedDate 
				from EmailToCandidateAttachment c WITH (NOLOCK)
					where c.EmailToCandidateID = @EmailToCandidateID
					AND c.CompanyID=@CompanyID


		UNION

		 SELECT c.EmailToCandidateAttachmentID
					,c.EmailToCandidateID
					,c.AttachmentName
					,c.DocumentExtension
					,c.DocumentType
					,c.CreatedModifiedDate 
				from ArchiveDBData.Sourcepros.EmailToCandidateAttachment c WITH (NOLOCK)
					where c.EmailToCandidateID = @EmailToCandidateID
					AND c.CompanyID=@CompanyID
	
	
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

