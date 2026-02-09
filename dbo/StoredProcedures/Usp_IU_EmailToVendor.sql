CREATE PROCEDURE [Usp_IU_EmailToVendor]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 19-Jan-16
	-- Description	: Insert or update EmailToVendor for individual 
	-- Parameters	: Exec [Usp_Get_EmailToVendor] 
	-- =============================================
	@EmailToVendorID INT
	,@FromEmailID INT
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
		IF @UserID<>0 AND @EmailStatusID<>0 AND  @EmailTo IS NOT NULL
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
						)

					SET @ID = IDENT_CURRENT('EmailToVendor')
		
				IF @ID<>0
					BEGIN
						INSERT INTO [dbo].EmailNotificationToVendor (EmailToVendorID,ActualSendDatetime,IsEmailSent)
							VALUES (@ID,GETDATE(),@IsInstantMail)
							


						IF (@BCCTo IS NOT NULL)
							BEGIN
								INSERT INTO [dbo].EmailToVendorBCC (EmailToVendorID,BCCTo)
									VALUES (@ID,RTRIM(LTRIM(@BCCTo)))
							END
						IF (@CCTo IS NOT NULL)
							BEGIN
								INSERT INTO [dbo].EmailToVendorCC (EmailToVendorID,CCTo)
									VALUES (@ID,RTRIM(LTRIM(@CCTo)))
							END
						IF (@VendorID=0 AND(@EmailTo IS NOT NULL Or  @EmailTo<>''))
							BEGIN
								DECLARE @tblVendor TABLE (rowId INT
										,VendorMail nvarchar(255))
								
								INSERT INTO @tblVendor
									SELECT * FROM DelimitedSplit8K(@EmailTo, ';')
										WHERE item<>''
								
								INSERT INTO [dbo].EmailToVendorTxn (EmailToVendorID,VendorID)
									Select @ID,VendorID from VendorMaster VM WITH(NOLOCK)
										INNER JOIN  @tblVendor TV ON VM.Email=tv.VendorMail 								
							END
						ELSE
							BEGIN
								INSERT INTO [dbo].EmailToVendorTxn (EmailToVendorID,VendorID)
									VALUES(@ID,@VendorID)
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
									)
								SELECT @ID,[AttachmentName]
								,[AttachedDocument]
								,RTRIM(LTRIM([DocumentExtension]))
								,RTRIM(LTRIM([DocumentType]))
								,GETDATE()
								FROM [EmailToVendorAttachment] WITH(NOLOCK)
									WHERE EmailToVendorID=@EmailToVendorID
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

