


-- =============================================
-- Author:		nikita
-- Create date: 22-09-2015
-- Description:get GetEmailToCandidate by Id to genrate EmailToCandidateSend template
-- 	Parameters	:	Exec [usp_GetEmailToCandidate] 1441526
-- =============================================
CREATE PROCEDURE [usp_GetEmailToCandidate]
	-- Add the parameters for the stored procedure here	
	@ID INT=0 
    
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	
	 select erm.EmailToCandidateID
			,erm.FromEmailID
			,erm.EmailTo			
			,erm.EmailSubject
			,erm.EmailBody
			--		  ,ISNULL(CONVERT(VARCHAR(10), erm.EmailSentDate, 101) + ' ' + RIGHT(CONVERT(VARCHAR, erm.EmailSentDate, 100), 7), '') EmailSentDate
			,EmailSendDate=erm.EmailSentDate
			,erm.EmailSentTypeID
			--,ETXN.CandidateID			
			,erm.RequirementID
			,isnull(cc.CCTo,'' ) as CC
			,isnull(bcc.BCCTo,'') as BCC
			--,isnull((select C.EmailReceiveFromSvcID, ETCT.CandidateID				 
			--	from EmailSendReceiveTxn c WITH (NOLOCK)
			--	INNER JOIN EmailToCandidateTxn ETCT WITH(NOLOCK) ON ETCT.EmailToCandidateTxnID = C.EmailToCandidateTxnID 
			--		where ETCT.EmailToCandidateID = erm.EmailToCandidateID	 for xml path('EmailReceiveFromSvc'), type			
			-- )  ,'')as 'EmailReceiveFromSvcID'
			,isnull((select top 1 c.EmailReceiveFromSvcID					 
				from EmailSendReceiveTxn c WITH (NOLOCK)
				INNER JOIN EmailToCandidateTxn ETCT WITH(NOLOCK) ON ETCT.EmailToCandidateTxnID = C.EmailToCandidateTxnID 
					where ETCT.EmailToCandidateID = erm.EmailToCandidateID				
			 ) ,'')as 'EmailReceiveFromSvcID'

			,isnull((select c.Email					 
				from FromEmailMaster c WITH (NOLOCK)
					where c.FromEmailID = erm.FromEmailID				
			 ) ,'')as 'EmailFrom'
			,isnull((select c.EmailToCandidateAttachmentID
					,c.EmailToCandidateID
					,c.AttachmentName
					,c.DocumentExtension
					,c.DocumentType
					,c.CreatedModifiedDate 
				from EmailToCandidateAttachment c WITH (NOLOCK)
					where c.EmailToCandidateID = erm.EmailToCandidateID
					for xml PATH('EmailToCandidateAttachment'), type
				 ) ,'')as 'EmailToCandidateAttachments'

	from EmailToCandidate erm WITH (NOLOCK)
	--left join EmailToCandidateTxn ETXN WITH (NOLOCK) on ETXN.EmailToCandidateID=erm.EmailToCandidateID
	left join EmailToCandidateBCC bcc WITH (NOLOCK) on bcc.EmailToCandidateID = erm.EmailToCandidateID
	left join EmailToCandidateCC cc WITH (NOLOCK) on cc.EmailToCandidateID = erm.EmailToCandidateID
	where erm.EmailToCandidateID=@ID
	for xml path('EmailToCandidateSend')

	
	
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

