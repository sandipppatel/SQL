
CREATE PROCEDURE [Usp_SC_IU_SubmissionResume]
	/*
Author		: Aravindhan
Created On	: 13-Jun-2022
Description	: [Usp_IU_SubmissionResume]
Replica from Usp_IU_SubmissionResume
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
	,@CompanyID INT = 0 --Added by Drashti on 31st may 2017
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT
		IF(@CompanyID IS NULL OR @CompanyID=0)
			BEGIN
				SET @CompanyID=1
			END
		IF(NOT EXISTS (SELECT 1 FROM [dbo].SubmissionResume WHERE ResumeID = @ResumeID))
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
					ModifiedDate,
					CompanyID--Added by Drashti on 31st may 2017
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
					GETDATE(),
					@CompanyID--Added by Drashti on 31st may 2017				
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
						--CompanyID = @CompanyID --Added by Drashti on 31st may 2017				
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

