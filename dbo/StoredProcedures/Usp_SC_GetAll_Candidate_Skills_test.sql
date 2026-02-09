
CREATE PROCEDURE [Usp_SC_GetAll_Candidate_Skills_test]
-- =============================================
-- Author:		Aravindhan Ravi
-- Create date: 08-Apr-2022
-- Description:	Get all Skills with count for my candidate matched with Requirement 
-- EXEC Usp_SC_GetAll_Candidate_Skills 3666,'All'
-- =============================================
-- Modified By : Aravindhan  
-- Modified Date :06-May-2022 
-- Description : Included search for Qualified submission skills for given requirement 
-- =============================================
-- Modified By : Aravindhan  
-- Modified Date :29-Jun-2022 
-- Description : ClientID parameter included
-- =============================================
@RequirementID AS INT = 0,
@ClientID AS INT = 0,
@CandidateType AS VARCHAR(50) = NULL
AS
BEGIN
	BEGIN TRY
	  SET NOCOUNT ON;
	
	 IF(@CandidateType = 'All')
							BEGIN					
								
								;with result as(
								
									SELECT DISTINCT 
										Rmatch.CandidateID
									FROM Resumematch Rmatch  WITH (NOLOCK)
									INNER JOIN Requirementmaster REQ WITH (NOLOCK) ON REQ.RequirementID = Rmatch.RequirementID									
									WHERE REQ.ClientID = @ClientID AND REQ.RequirementID = @RequirementID

									UNION	
								
									SELECT  
										S.CandidateID								
									FROM  requirementMAster RM  WITH (NOLOCK)
									LEFT JOIN Selection S WITH (NOLOCK)
										ON RM.RequirementID = S.RequirementID
									LEFT JOIN SingleSelection SS WITH (NOLOCK)
										ON SS.SelectionID=s.SelectionID
									LEFT JOIN MultipleSelection MSub WITH (NOLOCK)
										ON MSub.SelectionID = SS.SelectionID AND MSub.ActionTaken=3
									LEFT JOIN SubmissionTXN sTxn WITH (NOLOCK)
										ON sTxn.MultipleSelectionID = MSub.MultipleSelectionID
									LEFT JOIN SubmissionMaster SM WITH (NOLOCK)
										ON SM.SubmissionID = sTxn.SubmissionID
									WHERE S.RequirementID = @RequirementID
										AND RM.ClientID = @ClientID
										AND (SS.ActionId = 3 and SM.SubmissionStatus = 2)
								UNION		
										
									SELECT  
										S.CandidateID								
									FROM  requirementMAster RM  WITH (NOLOCK)
									LEFT JOIN Selection S WITH (NOLOCK)
										ON RM.RequirementID = S.RequirementID
									LEFT JOIN SingleSelection SS WITH (NOLOCK)
										ON SS.SelectionID=s.SelectionID
									LEFT JOIN MultipleSelection MSub WITH (NOLOCK)
										ON MSub.SelectionID = SS.SelectionID AND MSub.ActionTaken=3																	
									WHERE S.RequirementID = @RequirementID
										AND RM.ClientID = @ClientID
										AND (SS.ActionId >= 4 ) 
										AND (SS.ActionID NOT IN (8,10))	) 

 
		SELECT 			
		  DISTINCT SM.SkillName AS Label, 0 AS Id, count(temp.CandidateID) AS [Count]	 			 	
		From result As temp WITH (NOLOCK) 									
		INNER JOIN CandidateResume CR WITH (NOLOCK) 
			ON temp.CandidateID = CR.CandidateID
		INNER JOIN ResumeSkills RS WITH (NOLOCK) 
			ON CR.ResumeID = RS.ResumeID
		LEFT join SkillDetail SD WITH (NOLOCK) 
			ON RS.SkillsID = SD.SkillsID
		LEFT join SkillMaster SM WITH (NOLOCK) 
			ON SD.SkillID = SM.SkillID
		WHERE  SM.SkillID IS NOT NULL -- temp.RequirementID = @RequirementID AND  AND  S.ClientId = @ClientID
		GROUP BY SM.SkillName,  temp.CandidateID 

--ORDER BY  [Count] Desc
			END

--SELECT 
--	  DISTINCT SM.SkillName AS Label, 0 AS Id, count(S.CandidateID) AS [Count]	 		
--			FROM dbo.Selection AS S WITH (NOLOCK) 
--			INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
--			INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID 
--			INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID 
--			INNER JOIN dbo.SubmissionMaster AS SBM WITH (NOLOCK) ON SBM.SubmissionID = ST.SubmissionID
--			INNER JOIN dbo.RequirementMaster AS RM  WITH (NOLOCK) ON  RM.RequirementID = S.RequirementID				
--		INNER JOIN CandidateResume CR WITH (NOLOCK) 
--			ON S.CandidateID = CR.CandidateID
--		INNER JOIN ResumeSkills RS WITH (NOLOCK) 
--			ON CR.ResumeID = RS.ResumeID
--		LEFT join SkillDetail SD WITH (NOLOCK) 
--			ON RS.SkillsID = SD.SkillsID
--		LEFT join SkillMaster SM WITH (NOLOCK) 
--			ON SD.SkillID = SM.SkillID
--WHERE S.RequirementID = @RequirementID AND  SM.SkillID IS NOT NULL AND
--(SS.ActionID >= 3) AND (SS.ActionID NOT IN (8, 9)) AND SBM.SubmissionStatus in (1,2)	AND RM.ClientId = @ClientID
--GROUP BY SM.SkillName,  S.CandidateID 

--ORDER BY  [Count] Desc
	 -- END
	 
	 
	 
	  SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
    END CATCH;
END

GO

