

CREATE PROCEDURE [Usp_ClientPortal_Iu_CandidateResume]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 2023-12-03
-- Description:	Add candidate resume
-- =============================================
@CandidateID INT = 0,
@ResumeID INT = 0,
@ResumeLable VARCHAR(100) = NULL,
@ResumeContentType VARCHAR(100) = NULL,
@ResumeContent VARCHAR(MAX) = NULL,
@ResumeContentBinary VARBINARY(MAX) = NULL,
@ResumeExtension VARCHAR(10) = NULL,
@CompanyID INT = 1
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
		-- Add/Update data into CandidateResume
		IF (@ResumeLable IS NOT NULL
			AND @ResumeContent IS NOT NULL)
		BEGIN
			IF (NOT EXISTS (SELECT
						1
					FROM CandidateResume WITH (NOLOCK)
					WHERE CandidateID = @CandidateID)
				)
			BEGIN
				INSERT INTO [dbo].CandidateResume (ResumeLabel,
				ResumeContent,
				CreatedDate,
				CandidateID,
				CompanyID)
					VALUES (@ResumeLable, @ResumeContent, GETDATE(), @CandidateID, @CompanyID);

				INSERT INTO [dbo].DisplayCandidateResume (CandidateID,
				HTMLResumeContent,
				CompanyID)
					VALUES (@CandidateID, @ResumeContent, @CompanyID);
			END;
			ELSE
			BEGIN
				UPDATE CandidateResume
				SET ResumeLabel = @ResumeLable
				   ,ResumeContent = @ResumeContent
				WHERE CandidateID = @CandidateID;
			END;


			-- Add/Update data into SubmissionResume
			INSERT INTO [dbo].SubmissionResume (CandidateID,
			[FileName],
			FileExtension,
			FileType,
			FileContent,
			CreatedBy,
			CreatedDate,
			CompanyID)
				VALUES (@CandidateID, REPLACE(@ResumeLable, ',', ''), @ResumeExtension, @ResumeContentType, @ResumeContentBinary, @CandidateID, GETDATE(), @CompanyID);
		END;
		SELECT @CandidateID;
		COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF @@trancount > 0
			ROLLBACK TRANSACTION;
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

