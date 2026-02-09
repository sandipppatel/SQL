




CREATE PROCEDURE [USP_Import_VeteranUserResumeToSourcePros]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 13-02-2017
	-- Description	: Insert Veteran User resume file
	-- =============================================
	-- Add the parameters for the stored procedure here		
@VeteranUserID int=0
----veterans Resume file 
,@DocumentName varchar(300) = NULL
,@DocumentType VARCHAR(255) = NULL
,@DocumentContent  VARBINARY(MAX)= NULL 
,@DocumentExtension VARCHAR(10)= NULL
AS
BEGIN
	BEGIN TRY
		---SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
	
		--------- RESUME FILE----------------
			IF @VeteranUserID <> 0
				BEGIN
					IF(@DocumentContent IS NOT NULL)
						BEGIN
							IF ( 
								NOT EXISTS ( SELECT 1 FROM VeteranUserResume WITH (NOLOCK)
									WHERE   VeteranUserID = @VeteranUserID
								))
								BEGIN
									INSERT INTO VeteranUserResume(DocumentName,DocumentType,DocumentExtension,DocumentContent,VeteranUserID)
										VALUES (@DocumentName,@DocumentType,@DocumentExtension,@DocumentContent,@VeteranUserID)
								END
							ELSE
								BEGIN
									UPDATE VeteranUserResume 
									SET DocumentName=@DocumentName
										,DocumentType=@DocumentType
										,DocumentExtension=@DocumentExtension
										,DocumentContent=@DocumentContent
										WHERE VeteranUserID=@VeteranUserID
								END
						END
				END
		--------END OF RESUME FILE -----------------------




		-------- Candidate Resume ------------------------
		DECLARE @CandidateID int = 0 , @CaseWorkerId int = 0 , @Createddate Datetime = NULL
		Select @CandidateID = CandidateID, @CaseWorkerId = CreatedBy , @Createddate = CreatedDate from CandidatePortal 
			Where  EXISTS (Select 1 from VeteranUserMaster Where VeteranUserID = @VeteranUserID AND PortalResumeID = VeteranUniqueID)
			
	


		IF(	NOT EXISTS (
					SELECT 1
						FROM SubmissionResume WITH(NOLOCK)
						WHERE CandidateID = @CandidateID AND [FileName] = @DocumentName
						)
					)
			BEGIN
					INSERT INTO [dbo].[SubmissionResume]
							   ([CandidateID]
							   ,[FileName]
							   ,[FileExtension]
							   ,[FileType]
							   ,[FileContent]
							   ,[CreatedBy]
							   ,[CreatedDate]
							   ,[ModifiedBy]
							   ,[ModifiedDate])
						 VALUES
							   (@CandidateID
							   ,@DocumentName
							   ,@DocumentExtension
							   ,@DocumentType
							   ,@DocumentContent
							   ,@CaseWorkerId
							   ,@CreatedDate
							   ,@CaseWorkerId
							   ,GETDATE())
 


			END
		


		-------- Candidate Resume ------------------------
		
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

