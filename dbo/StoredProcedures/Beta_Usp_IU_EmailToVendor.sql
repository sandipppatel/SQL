CREATE PROCEDURE [Beta_Usp_IU_EmailToVendor]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 22-1-2019
	-- Description	: Insert or update EmailToVendor for individual 
	-- Parameters	: Exec [Beta_Usp_IU_EmailToVendor] 
	-- =============================================
	@EmailToVendorID INT = 0
	,@FromEmailID INT = 0
	,@EmailTo VARCHAR(MAX)=NULL
	,@EmailSubject VARCHAR(MAX) = NULL
	,@EmailBody VARCHAR(MAX) = NULL
	,@RequirementID INT = NULL
	,@UserID INT=0
	,@EmailStatusID INT=0
	,@IsMailSendToSubcontractor BIT = 0
	,@BCCTo VARCHAR(MAX) = ''
	,@CCTo VARCHAR(MAX) = ''
	,@IsInstantMail BIT=0
	,@VendorID INT=0 
	,@ATTACH  EmailToVendorAttachType READONLY
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF @BCCTo=''
			BEGIN
				SET @BCCTo=NULL
			END
		IF @CCTo=''
			BEGIN
				SET @CCTo=NULL
			END
		DECLARE @ID INT=0
		IF @EmailStatusID NOT IN (1,2,3)
		BEGIN
			SET @EmailStatusID = NULL
		END
		IF @UserID<>0 AND  @EmailTo IS NOT NULL
			BEGIN
				INSERT INTO [dbo].EmailToVendor (
						FromEmailID
						,EmailTo
						,EmailSubject
						,EmailBody
						,EmailSentDate
						,RequirementID
						,UserID
						,EmailStatusID
						,IsMailSendToSubcontractor
						,CompanyID
						)
					VALUES (
						@FromEmailID
						,RTRIM(LTRIM(@EmailTo))
						,RTRIM(LTRIM(@EmailSubject))
						,RTRIM(LTRIM(@EmailBody))
						,GETDATE()
						,@RequirementID
						,@UserID
						,@EmailStatusID
						,@IsMailSendToSubcontractor
						,@CompanyID
						)

					SET @ID = IDENT_CURRENT('EmailToVendor')
		
				IF @ID<>0
					BEGIN
						INSERT INTO [dbo].EmailNotificationToVendor (EmailToVendorID,ActualSendDatetime,IsEmailSent,CompanyID)
							VALUES (@ID,GETDATE(),@IsInstantMail,@CompanyID)
							


						IF (@BCCTo IS NOT NULL)
							BEGIN
								INSERT INTO [dbo].EmailToVendorBCC (EmailToVendorID,BCCTo,CompanyID)
									VALUES (@ID,RTRIM(LTRIM(@BCCTo)),@CompanyID)
							END
						IF (@CCTo IS NOT NULL)
							BEGIN
								INSERT INTO [dbo].EmailToVendorCC (EmailToVendorID,CCTo,CompanyID)
									VALUES (@ID,RTRIM(LTRIM(@CCTo)),@CompanyID)
							END
						IF (@VendorID=0 AND(@EmailTo IS NOT NULL Or  @EmailTo<>''))
							BEGIN
								DECLARE @tblVendor TABLE (rowId INT
										,VendorMail nvarchar(255))
								
								INSERT INTO @tblVendor
									SELECT * FROM Split(@EmailTo, ';')
								INSERT INTO [dbo].EmailToVendorTxn (EmailToVendorID,VendorID,CompanyID)
									Select @ID,VendorID,CompanyID from VendorMaster VM WITH(NOLOCK)
										INNER JOIN  @tblVendor TV ON VM.Email=tv.VendorMail 
										Where CompanyID=@CompanyID								
							END
						ELSE
							BEGIN
								INSERT INTO [dbo].EmailToVendorTxn (EmailToVendorID,VendorID,CompanyID)
									VALUES(@ID,@VendorID,@CompanyID)
							END

						IF(@EmailStatusID=2 AND @EmailToVendorID<>0)
							BEGIN
								INSERT INTO [EmailToVendorAttachment]
									 ([EmailToVendorID]
									,[AttachmentName]
									,[AttachedDocument]
									,[DocumentExtension]
									,[DocumentType]
									,[CreatedModifiedDate]
									,[CompanyID]
									)
								SELECT @ID,[AttachmentName]
								,[AttachedDocument]
								,RTRIM(LTRIM([DocumentExtension]))
								,RTRIM(LTRIM([DocumentType]))
								,GETDATE()
								,CompanyID
								FROM [EmailToVendorAttachment] WITH(NOLOCK)
									WHERE EmailToVendorID=@EmailToVendorID AND CompanyID=@CompanyID
							END
							
						 INSERT INTO [dbo].[EmailToVendorAttachment]
							  ([EmailToVendorID]
								,[AttachmentName]
								,[AttachedDocument]
								,[DocumentExtension]
								,[DocumentType]
								,[CreatedModifiedDate]

							  )  
						  SELECT @ID
								,RTRIM(LTRIM(AttachmentName))
								,AttachedDocument
								,RTRIM(LTRIM(DocumentExtension))
								,RTRIM(LTRIM(DocumentType)), GETDATE() FROM  @ATTACH;
					END
			END


		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

