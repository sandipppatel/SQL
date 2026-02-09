CREATE PROCEDURE [dbo].[Usp_SC_GetAll_CandidateExperienceLevelOptions]
-- =============================================
-- Author:		Hrishikesh Nangare
-- Create date: 04-11-2025
-- Description:	Get Candidate Experience Level Options Data
-- EXEC Usp_SC_GetAll_CandidateExperienceLevelOptions 2833054

-- Updated By: Hrishikesh Nangare
-- Updated Date: 30-12-2025
-- Description: Added parameter @CandidateID 
-- =============================================
@CandidateID INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
			ExperienceID,
			ExperienceName,
			Description,
			ToolTipText
		FROM ExperienceLevelMaster
		WHERE IsActive = 1

		SELECT 
			CandidateID,
			CandidateExperienceLevelID,
			ExperienceID
		FROM CandidateExperienceLevel
		WHERE CandidateID=@CandidateID
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH
END

GO

