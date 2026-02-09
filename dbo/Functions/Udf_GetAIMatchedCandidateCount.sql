CREATE FUNCTION [dbo].[Udf_GetAIMatchedCandidateCount]
(
    @RequirementID INT=0,
    @RequirementSourceID INT = 0, -- Default to 1 if not provided
    @MinScore DECIMAL(5,2) = NULL -- Default to NULL if not provided
)
/*
Author: Brijesh 
Created On: 21/08/2024
Description: Return the count of AI matched candidates
*/
RETURNS INT
AS
BEGIN
    DECLARE @MatchedCount INT;

    SELECT @MatchedCount = COUNT(canM.CandidateID)
    FROM ResumeMatch Rmatch WITH(NOLOCK) 
				--INNER JOIN vw_CandidateBasicDetail CM WITH (NOLOCK) ON Rmatch.CandidateID=CM.CandidateID
				INNER JOIN CandidateMaster canM WITH (NOLOCK) ON canM.CandidateID = Rmatch.CandidateID
                LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = canM.CandidateID
                INNER JOIN CompanyMaster Company WITH (NOLOCK) ON Company.CompanyID = canM.CompanyID 
                LEFT JOIN dbo.vw_CandidateJobTypes CJT WITH (NOLOCK) ON CJT.CandidateID = canM.CandidateID
				LEFT JOIN dbo.vw_CandidateSkills CSK WITH (NOLOCK) ON CSK.CandidateID = canM.CandidateID
				LEFT JOIN candidateCONtacttxn CCT WITH (NOLOCK) ON canM.CandidateID = CCT.candidateID				
				LEFT JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) ON AM.addressID = CCT.addressID				
				LEFT JOIN CandidateVisa cv WITH (NOLOCK) ON cv.CandidateID = canM.CandidateID
				LEFT JOIN VisaMaster VM WITH (NOLOCK) ON vm.VisaID = cv.VisaID
				LEFT JOIN ResumeExperiences RE WITH (NOLOCK) ON RE.ResumeID = CR.ResumeID
				LEFT JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID
				LEFT JOIN ExperienceJobTitle EJT WITH (NOLOCK) ON EJT.ExperienceDetailID = ED.ExperienceDetailID
				LEFT JOIN CandidateSalary CS WITH (NOLOCK) ON cs.CandidateID = canM.CandidateID
				LEFT OUTER JOIN ( SELECT s.CandidateID ,COUNT(1) AS SubmissionHistory
						FROM Selection S WITH (NOLOCK)
							INNER JOIN MultipleSelection MS WITH (NOLOCK) ON s.SelectionID = MS.SelectionID
						WHERE ms.ActionTaken>=3
						GROUP BY s.CandidateID
					) AS cand ON cand.CandidateID = canM.CandidateID
				LEFT JOIN
                      (
                          SELECT DISTINCT
                                 CandidateID,
                                 SUM(CASE
                                         WHEN cfg.Flagid = 5
                                         THEN 1
                                         ELSE 0
                                     END) hotlisted,
                                 SUM(CASE
                                         WHEN cfg.Flagid = 9
                                         THEN 1
                                         ELSE 0
                                     END) DNC,
                                 SUM(CASE
                                         WHEN cfg.Flagid = 8
                                         THEN 1
                                         ELSE 0
                                     END) UnSubscribe,
                                 SUM(CASE
                                         WHEN cfg.Flagid = 10
                                         THEN 1
                                         ELSE 0
                                     END) Nothireable
                          FROM CandidateFlag cfg WITH (NOLOCK)
                          WHERE cfg.FlagID IN(5, 8, 9, 10)
                          GROUP BY cfg.CandidateID
                      ) FLAGS ON FLAGS.CandidateID = canM.CandidateID
				
				WHERE Rmatch.RequirementID=@RequirementID 
				AND ((@RequirementSourceID IS NOT NULL AND Rmatch.RequirementSourceID = @RequirementSourceID )
					OR RMatch.RequirementSourceID = 1)
				AND ((@MinScore IS NOT NULL AND @MinScore > 0 AND Rmatch.Score >= @MinScore) OR 1=1)
     -- SELECT @MatchedCount
    RETURN @MatchedCount;
END;

GO

