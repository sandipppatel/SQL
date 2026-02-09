-- =============================================
-- Author:		nikita
-- Create date: 16-09-2015
-- Description:get EmailReceiveFromSvcMaster by Id to genrate emailsend template
-- 	Parameters	:	Exec [usp_GetEmailReceiveFromSvcMaster] 487881
-- =============================================
CREATE PROCEDURE [usp_GetEmailReceiveFromSvcMaster]
	-- Add the parameters for the stored procedure here	
	@ID INT=0 
    
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	
	 select erm.EmailReceiveFromSvcID
			,erm.EmailTo
			,erm.EmailFrom
			,erm.EmailSubject
			,erm.EmailBody
			,erm.BodyType
			,erm.EmailFolderID			
			,erm.CompanyID
			,erm.EmailActualDate
			,EmailReceiveDate=erm.EmailActualDate
			,erm.FromEmailID
			,isnull(cc.CCTo,'' ) as CC
			,isnull(bcc.BCCTo,'') as BCC
			,isnull((select c.EmailReceiveFromSvcAttachmentID
					,c.EmailReceiveFromSvcID
					,c.AttachmentName
					,c.DocumentExtension
					,c.DocumentType
					,c.CreatedModifiedDate 
				from EmailReceiveFromSvcAttachment c with (nolock)
					where c.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
					for xml PATH('EmailReceiveFromSvcAttachment'), type
			 ) ,'')as 'EmailReceiveFromSvcAttachments'
			--,isnull((select bcc.* 
			--	from EmailReceiveFromSvcBCC bcc with (nolock)
			--		where bcc.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
			--		for xml PATH('EmailReceiveFromSvcBCCMetadata'), type
			-- ),'') as 'EmailReceiveFromSvcBCCs'
			--,isnull((select cc.*
			--	from EmailReceiveFromSvcCC cc with (nolock)
			--		where cc.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
			--		for xml PATH('EmailReceiveFromSvcCCMetadata'), type
			-- ),'') as 'EmailReceiveFromSvcCCs'
			,isnull((select can.EmailReceiveFromSvcCandidateID
							,can.EmailReceiveFromSvcID
							,can.CandidateID
				from EmailReceiveFromSvcCandidate can with (nolock)
					where can.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
					for xml PATH('EmailReceiveFromSvcCandidateMetadata'), type
			 ),'') as 'EmailReceiveFromSvcCandidates'
			,isnull((select req.EmailReceiveFromSvcReqID
							,req.EmailReceiveFromSvcID
							,req.RequirementID 
				from EmailReceiveFromSvcRequirement req with (nolock)
					where req.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
					for xml PATH('EmailReceiveFromSvcRequirementMetadata'), type
			 ) ,'')as 'EmailReceiveFromSvcRequirements'
	from EmailReceiveFromSvcMaster erm with (nolock)
	left join EmailReceiveFromSvcCC cc with (nolock) on cc.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID 
	left join EmailReceiveFromSvcBCC bcc with (nolock) on bcc.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID 
	where erm.EmailReceiveFromSvcID=@ID
	for xml path('EmailSend')

	
	
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

