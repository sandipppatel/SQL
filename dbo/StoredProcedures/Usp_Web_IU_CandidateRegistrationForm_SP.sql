CREATE PROCEDURE[Usp_Web_IU_CandidateRegistrationForm_SP]
-- =============================================
-- Author:		Sweta Rana
-- Create date: 4-10-2019
-- Description:	Insert / Update Candidate Registration Form 
-- Tables : CandidateRegistrationForm
-- =============================================
-- Add the parameters for the stored procedure here
@CandidateRegistrationFormID           INT           = 0,
@CandidateID           INT           = 0,
@AttachmentName       VARCHAR(300)  = NULL,
@AttachedDocument  varbinary(max) =NULL,
@DocumentExtension    VARCHAR(10)  = NULL,
@DocumentType VARCHAR(255)  = NULL,
@CreatedModifiedDate Datetime =NULL,
@CompanyID INT =0
AS
     BEGIN
	  BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
			 DECLARE @ID INT
			  BEGIN TRANSACTION;
			IF(NOT EXISTS (SELECT 1 FROM [dbo].CandidateRegistrationForm WITH(NOLOCK) WHERE CandidateID = @CandidateID))
			BEGIN 
				IF(@AttachedDocument IS NOT NULL)
				BEGIN
					INSERT INTO [dbo].[CandidateRegistrationForm]
					([CandidateID]
					,[AttachmentName]
					,[AttachedDocument]
					,[DocumentExtension]
					,[DocumentType]
					,[CreatedModifiedDate]
					,[CompanyID])
					VALUES
					(
					@CandidateID,
					@AttachmentName,
					@AttachedDocument,
					@DocumentExtension,
					@DocumentType,
					GETDATE(),
					@CompanyID

					)
				END
			
			END
			ELSE
				BEGIN
				IF(@AttachedDocument IS NOT NULL)
				BEGIN
					UPDATE [dbo].[CandidateRegistrationForm]
					SET 
				   [AttachmentName] = @AttachmentName
				   ,[AttachedDocument] = @AttachedDocument
				   ,[DocumentExtension] = @DocumentExtension
				   ,[DocumentType] = @DocumentType
				   ,[CreatedModifiedDate] = GETDATE()
				 WHERE 
					 @CandidateRegistrationFormID=@CandidateRegistrationFormID
					 AND CandidateID=@CandidateID
					AND CompanyID=@CompanyID
					END
				 END
			
			
			  COMMIT TRANSACTION;
		END TRY
	 BEGIN CATCH
             IF @@TRANCOUNT > 0
                 BEGIN
                     ROLLBACK TRANSACTION;
                 END;
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

