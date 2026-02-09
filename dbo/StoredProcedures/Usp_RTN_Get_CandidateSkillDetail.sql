
CREATE PROCEDURE [Usp_RTN_Get_CandidateSkillDetail] 

/*
Author		 :	SANDIP PATEL
Created ON.	 :	08/01/2018
Description	 :	Candidate Master info for individual candidate skill details for RTN app.
Parameter		 :	EXEC [Usp_RTN_Get_CandidateSkillDetail] @CandidateID = 1241093
				EXEC [Usp_RTN_Get_CandidateSkillDetail] @Email=N'chowsonya@yahoo.com'
				EXEC [Usp_RTN_Get_CandidateSkillDetail] @CandidateID=1, @Email=N'chowsonya@yahoo.com'

*/
--Change History ----------------------------------------------------------------------------
--SrNo.			Changed by				Changed Date				Desc.
--4               Sunil Jadhav            18-oct-2023                 Get only top 20 Skills Based on Skill detail Priority Level --Req From AI team 

@CandidateID INT          = 0,
@Email       VARCHAR(255) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF @CandidateID IS NULL
                 BEGIN
                     SET @CandidateID = 0;
                 END;
             IF NOT EXISTS
             (
                 SELECT 1
                 FROM CandidateResume CR WITH (NOLOCK)
                      INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.ResumeID = CR.ResumeID
                      INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillsID = RS.SkillsID
                      INNER JOIN SkillMaster SM WITH (NOLOCK) ON SD.SkillID = SM.SkillID
                 WHERE CR.CandidateID = @CandidateID
             )
                 BEGIN
                     SELECT *
                     FROM dbo.UDF_GetSPStatusAndMessage(0, 207);
                     RETURN;
                 END;
             ELSE
                 BEGIN
						SELECT  CM.CandidateID,
							sm.SkillID,
							Sm.SkillName,  -- Changed 1, 1 to 1, 2
							slm.SkillLevelID,
							slm.SkillLevelName,
							sd.SkillDetailID,
							sd.YearsUsed,
							sd.LastUsed
						FROM CandidateResume SR WITH (NOLOCK)
						INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.ResumeID = SR.ResumeID
						INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillsID = RS.SkillsID
						INNER JOIN SkillDetailPriorityLevel SDPL WITH (NOLOCK) ON SD.SkillDetailID = SDPL.SkillDetailID
						INNER JOIN SkillMaster SM WITH (NOLOCK) ON SD.SkillID = SM.SkillID
						INNER JOIN SkillLevelMaster SLM WITH (NOLOCK) ON SLM.SkillLevelID = SD.SkillLevelID
						INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SR.CandidateID
						WHERE ((@CandidateID <> 0
							AND CM.CandidateID = @CandidateID)
							OR (@CandidateID = 0
								AND 1 = 1))
							AND ((@Email <> ''
								AND @Email IS NOT NULL
								AND Email = @Email)
								OR ((@Email = ''
									OR @Email IS NULL)
									AND 1 = 1))
						ORDER BY SDPL.PriorityLevel DESC
						;
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             SELECT *
             FROM DBO.UDF_GetSPStatusAndMessage(0, 15);
         END CATCH;
     END;

GO

