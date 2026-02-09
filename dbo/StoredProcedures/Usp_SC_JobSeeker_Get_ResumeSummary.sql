

CREATE PROCEDURE  [Usp_SC_JobSeeker_Get_ResumeSummary] 
-- =============================================
-- Author		:Haresh Kyada
-- Create date	:04 OCT 2022
-- =============================================
@CandidateID INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
			CM.CandidateID
			,ResumeSummary
			,ExecutiveSummary
			,ED.TotalYears
			,ED.USExperience
			,ED.Notes
			,ED.ExperiencesID
			,job.JobTitleText
			FROM CandidateMaster CM WITH(NOLOCK)
			LEFT JOIN CandidateProfessionalSummaryDetails CPS WITH(NOLOCK)
				ON CPS.CandidateID=CM.CandidateID
			LEFT JOIN CandidateResume CR WITH(NOLOCK)
				ON CR.CandidateID=CM.CandidateID
			LEFT JOIN ResumeExperiences RE WITH(NOLOCK)
				ON RE.ResumeID=CR.ResumeID
			LEFT JOIN ExperienceDetail ED WITH(NOLOCK)
				ON ED.ExperiencesID=RE.ExperiencesID
			LEFT JOIN (SELECT TOP 1 JTM.JobTitleText,CT.CandidateID 
				FROM CandidateDesiredJobTitleTxn CT WITH(NOLOCK)
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK)
					ON CT.JobTitleID=JTM.JobTitleID
				where candidateID=@CandidateID ORDER By CandidateDesiredJobTitleTxnID ASC)job
				on job.CandidateID=CM.CandidateID
			WHERE CM.CandidateID=@CandidateID 

	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END;

GO

