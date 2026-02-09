CREATE PROCEDURE [Usp_Delete_SubmissionResume]
	-- =============================================
	-- Author: Nehal
	-- Create date	: 19-01-2016
	-- Description	: Delete SubmissionResume for individual 
	--Parameters	: Exec [Usp_Delete_SubmissionResume] @ResumeID
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@ResumeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM SubmissionResume
				WHERE ResumeID = @ResumeID
				)
		BEGIN
			DELETE
			FROM SubmissionResume
			WHERE ResumeID = @ResumeID

			SET @ID = @ResumeID
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

