
CREATE PROCEDURE [Usp_SC_GetAll_Candidate_Source_test]
-- =============================================
-- Author:		Aravindhan Ravi
-- Create date: 08-Apr-2022
-- Description:	Get all source with count for my candidate matched with Requirement 
-- EXEC Usp_SC_GetAll_Candidate_Source 3666
-- =============================================
-- =============================================
-- Revised By :		Aravindhan Ravi
-- Revised On :    09-May-2022
-- Description:	Get all source with count  - Qualified Submission results included
-- EXEC Usp_SC_GetAll_Candidate_Source 3666
-- =============================================
-- =============================================
-- Author:		Aravindhan
-- Create date: 20-Jun-2022
-- Description:	Included CandidateType filter
-- EXEC Usp_SC_GetAll_Candidate_Source 3666,3462,'All'
-- =============================================
-- Author:		Aravindhan
-- Create date: 29-Jun-2022
-- Description:	Included ClientID as paramter
-- EXEC Usp_SC_GetAll_Candidate_Source 3666,3462,'All'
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

 
			SELECT  SM.CandidateSourceMasterID AS Id,ISNULL(Sm.SourceText,'') AS Label,Count(temp.CandidateID) AS [Count]
			From result As temp WITH (NOLOCK) 
			INNER JOIN CandidateMaster Cand WITH (NOLOCK)  ON Cand.CandidateID = temp.candidateID
			LEFT JOIN CandidateSourceMaster SM  WITH (NOLOCK) ON SM.CandidateSourceMasterID = Cand.CandidateSourceMasterID			
		WHERE  SM.CandidateSourceMasterID IS NOT NULL
		GROUP BY SM.CandidateSourceMasterID,ISNULL(Sm.SourceText,'')
			
		ORDER BY [Count] DESC
		
	END
	--	SELECT  
	--	 SM.CandidateSourceMasterID AS Id
	--	,ISNULL(Sm.SourceText,'') AS Label
	--	,Count(S.CandidateID) AS [Count]
	--FROM Candidatemaster Cand
	--		INNER JOIN dbo.Selection AS S WITH (NOLOCK) ON S.CandidateID = Cand.CandidateID
	--		INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
	--		INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID 
	--		INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID 
	--		INNER JOIN dbo.SubmissionMaster AS SBM WITH (NOLOCK) ON SBM.SubmissionID = ST.SubmissionID
	--		INNER JOIN dbo.RequirementMaster AS RM  WITH (NOLOCK) ON  RM.RequirementID = S.RequirementID				
	--		LEFT JOIN CandidateSourceMaster SM  WITH (NOLOCK) ON SM.CandidateSourceMasterID = Cand.CandidateSourceMasterID			
	--	WHERE S.RequirementID = @RequirementID AND RM.ClientID = @ClientID AND  SM.CandidateSourceMasterID IS NOT NULL
	--	GROUP BY SM.CandidateSourceMasterID,ISNULL(Sm.SourceText,'')
			
	--	ORDER BY [Count] DESC
	-- END
	  SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
    END CATCH;
END

GO

