CREATE PROCEDURE [Usp_IU_SubmissionResume]
	/*
Author		: Nehal
Created On	: 01/06/2015
Description	: [Usp_IU_SubmissionResume]
Parameters	:
			EXEC  [dbo].[Usp_IU_SubmissionResume]
				//Will provide you param soon		
*/
	@ResumeID int = 0
	,@CandidateID INT = 0
	,@FileName varchar(300) = NULL
	,@FileExtension varchar(10) = NULL
	,@FileType varchar(255) = NULL
	,@FileContent varbinary(max) 
	,@CreatedOrModifiedBy int = 0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT
	
	IF (@ResumeID = 0)
		BEGIN
			SELECT @ResumeID = ResumeID
			FROM SubmissionResume  WITH(NOLOCK)
			WHERE CandidateID = @CandidateID
		END

		IF(NOT EXISTS (SELECT 1 FROM [dbo].SubmissionResume WITH(NOLOCK) WHERE ResumeID = @ResumeID))
			BEGIN
				INSERT INTO [dbo].SubmissionResume 
				(					
					CandidateID,
					[FileName],
					FileExtension,
					FileType,
					FileContent,
					CreatedBy,
					CreatedDate,
					ModifiedBy,
					ModifiedDate
				)
				VALUES
				(
					@CandidateID,
					Replace(@FileName,',',''),
					@FileExtension,
					@FileType,
					@FileContent,
					@CreatedOrModifiedBy,
					GETDATE(),
					@CreatedOrModifiedBy,
					GETDATE()						
				)

				SELECT @ID = IDENT_CURRENT('SubmissionResume')
			END
		ELSE
			BEGIN
				UPDATE [dbo].SubmissionResume
					SET CandidateID = @CandidateID,
						[FileName] = Replace(@FileName,',',''),
						FileExtension = @FileExtension,
						FileType = @FileType,
						FileContent = @FileContent,						
						ModifiedBy = @CreatedOrModifiedBy,
						ModifiedDate = GETDATE()						
					WHERE ResumeID = @ResumeID
				SET @ID = @ResumeID
			END

		SELECT @ID

		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

