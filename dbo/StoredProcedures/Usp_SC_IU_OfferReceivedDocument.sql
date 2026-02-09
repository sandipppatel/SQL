
CREATE PROCEDURE [Usp_SC_IU_OfferReceivedDocument]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 27 JUL 2022
	-- Description	: Insert or update Offer Received Documents	
	-- =============================================
	@OfferReceivedDocumentID INT=0
	,@OfferReceivedInformationID INT = 0
	,@AttachedDocument VARBINARY(MAX)=NULL	
	,@DocumentExtension VARCHAR(10)=NULL
	,@AttachmentName VARCHAR(300)=NULL
	,@DocumentType VARCHAR(250)=NULL 
	,@CreatedBy INT=NULL
	,@CompanyID INT=1

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;


		-- --select user ID based on SA user
		--DECLARE @SPUserID INT=0			
		--SELECT @SPUserID=UserID FROM UserMaster WITH(NOLOCK) WHERE UserEmail IN(SELECT UserEmail FROM TalentArbor.dbo.UserMaster WITH(NOLOCK) WHERE UserID=@CreatedBy)


		DECLARE @ID INT
		IF (@OfferReceivedDocumentID=0)
			BEGIN
				INSERT INTO [dbo].OfferReceivedDocument (
					OfferReceivedInformationID
					,AttachmentName
					,AttachedDocument
					,DocumentExtension
					,DocumentType
					,CreatedBy
					,CreatedDate
					,CompanyID
					)
				VALUES (
					@OfferReceivedInformationID
					,@AttachmentName
					,@AttachedDocument
					,@DocumentExtension
					,@DocumentType
					,@CreatedBy
					,GETDATE()
					,@CompanyID
					)

				SET @ID = IDENT_CURRENT('OfferReceivedDocument')
			END
		ELSE
			BEGIN
				UPDATE [dbo].OfferReceivedDocument
				SET 
					OfferReceivedInformationID=@OfferReceivedInformationID
					,AttachmentName=@AttachmentName
					,AttachedDocument=@AttachedDocument
					,DocumentExtension=@DocumentExtension
					,DocumentType=@DocumentType
					,CreatedBy=@CreatedBy							
				WHERE OfferReceivedDocumentID = @OfferReceivedDocumentID
				SET @ID=@OfferReceivedDocumentID
			END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

