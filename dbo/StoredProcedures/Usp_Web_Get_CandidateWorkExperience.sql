
CREATE PROCEDURE[Usp_Web_Get_CandidateWorkExperience]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 23-03-2021
-- Description:	Get candidate work experience
-- EXEC Usp_Web_Get_CandidateWorkExperience 7129
-- =============================================
 @CandidateId AS INT
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		SELECT
			CPE.CandidatePastEmploymentID
		   ,CPE.CandidateId
		   ,CPE.EmployerName AS Company
		   ,CPE.JobTitle
		   ,CPE.StartDate
		   ,CPE.EndDate
		   ,CPE.IsCurrentlyWorkingHere
		   ,CPE.IsActive
		FROM CandidatePastEmployment CPE WITH (NOLOCK)
		WHERE CPE.CandidateId = @CandidateId AND CPE.IsActive = 1
		ORDER BY CPE.StartDate
	END TRY
	BEGIN CATCH
		IF @@trancount > 0
			ROLLBACK TRANSACTION;
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

