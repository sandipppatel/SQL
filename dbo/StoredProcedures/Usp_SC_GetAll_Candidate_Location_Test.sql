
-- =============================================
-- Author:		Aravindhan
-- Create date: 06-Apr-2022
-- Description:	Get all status with count for candidate
-- EXEC Usp_SC_GetAll_Candidate_Location 3666,'All'

-- ========Revision Hostory==================
-- Author:		Aravindhan
-- Create date: 20-Jun-2022
-- Description:	Get all status with count for candidate
-- EXEC Usp_SC_GetAll_Candidate_Location 3666,3462,'QualifiedSubmission'
-- =============================================
-- Author:		Aravindhan
-- Create date: 29-Jun-2022
-- Description:Included ClientId as parameter
-- EXEC Usp_SC_GetAll_Candidate_Location 3666,3462,'ALL'
-- =============================================
CREATE PROCEDURE [Usp_SC_GetAll_Candidate_Location_Test]
@RequirementID AS INT = 0,
@ClientID AS INT = 0,
@CandidateType AS VARCHAR(50) = NULL
AS
BEGIN
	BEGIN TRY
	  SET NOCOUNT ON;
	   
	 IF(@CandidateType = 'TotalCandidates')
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
			VCA.CityID AS Id,
			ISNULL(VCA.CityName, '') + ', ' + ISNULL(VCA.StateName, '') AS Label, 
		 	Count(VCA.CandidateID)  AS [Count]
	 	FROM vw_SC_Candidate_Address VCA
		INNER JOIN result As temp WITH (NOLOCK) 
			ON temp.CandidateID = VCA.CandidateID 
			
		WHERE  VCA.CityID IS NOT NULL 
			Group BY VCA.CityID, ISNULL(VCA.CityName, '') + ', ' + ISNULL(VCA.StateName, '') ORDER BY Count(VCA.CandidateID) DESC
		
			END
	  SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
    END CATCH;
END

GO

