
CREATE PROCEDURE[Usp_SC_JobSeeker_Get_LatestResume]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 19-07-2023
-- Description: Get Candidate Support Provider Connection Detail
-- EXEC Usp_SC_JobSeeker_Get_LatestResume 1
-- =============================================
@CandidateID INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		
		SELECT TOP 1 SR.ResumeID
			  ,SR.CandidateID
			  ,SR.FileName
			  ,SR.CreatedDate
			  ,SR.ModifiedBy
			  ,SR.ModifiedDate
			  ,SR.CompanyID
			  ,SR.IsActive
		FROM [dbo].SubmissionResume SR WITH (NOLOCK) 
        where SR.CandidateID = @CandidateID
		ORDER BY SR.ResumeID DESC
		

	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

