

CREATE PROCEDURE [Beta_usp_GetEmailReceiveFromSvcMaster]
-- =============================================
-- Author:		Sweta rana
-- Create date: 18-11-2018
-- Description:get EmailReceiveFromSvcMaster by Id to genrate emailsend template
-- 	Parameters	:	Exec [Beta_usp_GetEmailReceiveFromSvcMaster] 1,1663908
-- =============================================
	-- Add the parameters for the stored procedure here	
	@CompanyID tinyint=0,
	@ReceiveFromID INT=0 
    
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	
	--IF @ReceiveFromID<>0
	--	BEGIN
			IF EXISTS(SELECT 1 From EmailReceiveFromSvcMaster WITH(NOLOCK) where EmailReceiveFromSvcID=@ReceiveFromID  AND CompanyID = @CompanyID)
			BEGIN
							
								IF NOT EXISTS (SELECT 1 FROM EmailReceiveFromSvcACKFlag with (NOLOCK)
									 WHERE EmailReceiveFromSvcID=@ReceiveFromID and CompanyID = @CompanyID)
									BEGIN
										INSERT INTO EmailReceiveFromSvcACKFlag(AcknowledgeFlag,EmailReceiveFromSvcID, CompanyID)
										VALUES(1,@ReceiveFromID,@CompanyID)
									END
								ELSE
									BEGIN
										UPDATE  EmailReceiveFromSvcACKFlag SET AcknowledgeFlag = 1
										WHERE EmailReceiveFromSvcID=@ReceiveFromID and CompanyID = @CompanyID
									END
							

							
							SELECT erm.EmailReceiveFromSvcID
									,erm.EmailTo
									,erm.EmailFrom as FromEmail
									,erm.EmailSubject
									,erm.EmailBody
									,erm.BodyType
									,erm.EmailFolderID			
									,erm.CompanyID
									,erm.EmailActualDate
									,EmailReceiveDate=erm.EmailActualDate
									,erm.FromEmailID
									,isnull(cc.CCTo,'' ) as CCTo
									,isnull(bcc.BCCTo,'') as BCCTo
									,EmailForward= CAST('<b>To:</b>' as varchar)+CAST(ISNULL(erm.EmailTo,'') as varchar(max))+CAST('<br/><b>From:</b>' as varchar)+CAST(ISNULL(erm.EmailFrom,'') as varchar)+CAST('<br/><b>Sent:</b>' as varchar)+CAST(ISNULL(erm.EmailReceiveDate,'') as varchar)
									from EmailReceiveFromSvcMaster erm with (NOLOCK)
							left join EmailReceiveFromSvcCC cc WITH (NOLOCK) on cc.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID 
							left join EmailReceiveFromSvcBCC bcc WITH (NOLOCK) on bcc.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID 
							WHERE erm.EmailReceiveFromSvcID=@ReceiveFromID
							AND erm.CompanyID=@CompanyID
	
							select c.EmailReceiveFromSvcAttachmentID
											,c.EmailReceiveFromSvcID
											,c.AttachmentName
											,c.DocumentExtension
											,c.DocumentType
											,c.CreatedModifiedDate 
											,EmailToCandidateAttachmentID=c.EmailReceiveFromSvcAttachmentID
										FROM EmailReceiveFromSvcAttachment c WITH (NOLOCK)
											WHERE c.EmailReceiveFromSvcID =@ReceiveFromID AND c.CompanyID=@CompanyID

			
		END

				ELSE
					BEGIN

							IF NOT EXISTS (SELECT 1 FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag with (NOLOCK)
									 WHERE EmailReceiveFromSvcID=@ReceiveFromID)
									BEGIN
										INSERT INTO ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag(AcknowledgeFlag,EmailReceiveFromSvcID)
										VALUES(1,@ReceiveFromID)
									END
								ELSE
									BEGIN
										UPDATE  ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag SET AcknowledgeFlag = 1
										WHERE EmailReceiveFromSvcID=@ReceiveFromID
									END

								SELECT erm.EmailReceiveFromSvcID
									,erm.EmailTo
									,erm.EmailFrom as FromEmail
									,erm.EmailSubject
									,erm.EmailBody
									,erm.BodyType
									,erm.EmailFolderID			
									,erm.CompanyID
									,erm.EmailActualDate
									,EmailReceiveDate=erm.EmailActualDate
									,erm.FromEmailID
									,isnull(cc.CCTo,'' ) as CCTo
									,isnull(bcc.BCCTo,'') as BCCTo
									,EmailForward= CAST('<b>To:</b>' as varchar)+CAST(ISNULL(erm.EmailTo,'') as varchar(max))+CAST('<br/><b>From:</b>' as varchar)+CAST(ISNULL(erm.EmailFrom,'') as varchar)+CAST('<br/><b>Sent:</b>' as varchar)+CAST(ISNULL(erm.EmailReceiveDate,'') as varchar)
									from ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster erm with (NOLOCK)
							left join ArchiveDBData.Sourcepros.EmailReceiveFromSvcCC cc WITH (NOLOCK) on cc.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID 
							left join ArchiveDBData.Sourcepros.EmailReceiveFromSvcBCC bcc WITH (NOLOCK) on bcc.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID 
							WHERE erm.EmailReceiveFromSvcID=@ReceiveFromID
							AND erm.CompanyID=@CompanyID
	
								select c.EmailReceiveFromSvcAttachmentID
											,c.EmailReceiveFromSvcID
											,c.AttachmentName
											,c.DocumentExtension
											,c.DocumentType
											,c.CreatedModifiedDate 
											,EmailToCandidateAttachmentID=c.EmailReceiveFromSvcAttachmentID
										FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcAttachment c WITH (NOLOCK)
											WHERE c.EmailReceiveFromSvcID =@ReceiveFromID


						END
					
				--END
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

