

CREATE PROCEDURE [USP_Get_ARTIE_CandidatePastEmploymentDetails]
-- =============================================
-- Author      : Sunil Jadhav
-- Create date : 18-04-2023
-- Description : Select Candidate Past Employment INFO 
--==============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- =============================================
--DECLARE
@CandidateID INT =0 
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

		      SELECT CPE.CandidateID, 
			         CPE.JobTitle AS JobTitleText, 
					 CPE.StartDate AS ExperienceStart, 
					 CPE.EndDate AS ExperienceEnd,
                     CPE.YearsOfExperience AS ExperienceYears, 
					 CPE.PastEmploymentDescription AS ExperienceDetails, 
					 CPE.SkillsID AS SkillID,
					 ED.TotalYears AS TotalExperience 
		      FROM CandidatePastEmployment AS CPE WITH (NOLOCK)
			  INNER JOIN Candidateresume AS CR WITH (NOLOCK) ON CR.CandidateID=CPE.CandidateID
			  --INNER JOIN Resumeeducation AS RD  WITH (NOLOCK)ON CR.ResumeID=RD.ResumeID
			  INNER JOIN ResumeExperiences AS RE  WITH (NOLOCK) On CR.ResumeID=RE.ResumeID
			  INNER JOIN ExperienceDetail AS ED  WITH (NOLOCK) On  ED.ExperiencesID=RE.ExperiencesID
			   WHERE CPE.CandidateID = @CandidateID


		SET NOCOUNT OFF;
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

