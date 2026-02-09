CREATE PROCEDURE [USP_Get_ARTIE_CandidateSkillDetails]
-- =============================================
--		Author : Sunil Jadhav
-- Create date : 23-06-2022
-- Description : Insert/update Candidate ResumeInfo for AI team 
--==============================================
--Change History
--Sr,No         Name                   Date              CAB ID/Reason															Changes 
-- 1.		Anugrah Shrivastava	     14 August 2023		Want to fetch skills from the original skilldetail table	    Updated the select query to use SKillDetail table instead of CandidateSkillMaster
-- 2.           Sunil Jadhav          18-oct-2023                 Get only top 20 Skills Based on Skill detail Priority Level --Req From AI team 
-- =============================================
--DECLARE
@CandidateID INT =0
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
	
		
		SELECT  SM.SkillName 
		FROM CandidateResume CR WITH(NOLOCK) 
		INNER JOIN ResumeSkills RS WITH(NOLOCK)
		ON CR.ResumeID = RS.ResumeID 
		INNER JOIN SkillDetail SD WITH(NOLOCK)
		ON SD.SkillsID = RS.SkillsID
		INNER JOIN SkillDetailPriorityLevel SDPL WITH (NOLOCK) 
		ON SD.SkillDetailID=SDPL.SkillDetailID
		INNER JOIN SkillMaster SM WITH(NOLOCK)
		ON SM.SkillID = SD.SkillID
		WHERE CR.CandidateID = @CandidateID
		ORDER BY SDPL.PriorityLevel DESC

		SET NOCOUNT OFF;
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

