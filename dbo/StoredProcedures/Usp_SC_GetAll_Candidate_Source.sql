

CREATE PROCEDURE [Usp_SC_GetAll_Candidate_Source]
-- =============================================
-- Author:		Aravindhan Ravi
-- Create date: 08-Apr-2022
-- Description:	Get all source with count for my candidate matched with Requirement 
-- EXEC Usp_SC_GetAll_Candidate_Source 46191,'QualifiedSubmission'
-- =============================================
-- Revised By  :		Aravindhan Ravi
-- Create date :        09-May-2022
-- Description :		Get all source with count for my candidate matched with Qualified Submission 
-- =============================================
-- Author:		Aravindhan
-- Create date: 20-Jun-2022
-- Description:	Included CandidateType filter
-- EXEC Usp_SC_GetAll_Candidate_Source 46191,3462,'PotentialMatches'
-- =============================================
-- Author:		Aravindhan
-- Create date: 29-Jun-2022
-- Description:	Included ClientID 
-- EXEC Usp_SC_GetAll_Candidate_Source 46191,'QualifiedSubmission'
-- =============================================

@RequirementID AS INT = 0,
@ClientID AS INT = 0,
@CandidateType AS VARCHAR(50) = null
AS
BEGIN
	BEGIN TRY
	  SET NOCOUNT ON;
	  SELECT @ClientID=ClientID FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID
BEGIN
IF @CandidateType = 'PotentialMatches'

	SELECT  
		 PM.PortalID AS Id
		,ISNULL(PM.PortalName,'') AS Label
		,Count(Rmatch.CandidateID) AS [Count]
	FROM Candidatemaster Cand
		INNER JOIN Resumematch Rmatch WITH (NOLOCK) 
			ON Rmatch.CandidateID = cand.CandidateID
		INNER JOIN Requirementmaster REQ WITH (NOLOCK) 
			ON REQ.RequirementID = Rmatch.RequirementID
		LEFT JOIN CandidatePortal PM 
			ON PM.CandidateID = Cand.CandidateID
		WHERE REQ.RequirementID = @RequirementID AND REQ.ClientID = @ClientID AND  PM.PortalID IS NOT NULL
		GROUP BY PM.PortalID,ISNULL(PM.PortalName,'')  

		ORDER BY [Count] DESC		 
END
BEGIN
IF @CandidateType = 'QualifiedSubmission'
SELECT  
		 PM.PortalID AS Id
		,ISNULL(PM.PortalName,'') AS Label
		,Count(S.CandidateID) AS [Count]	
		FROM dbo.Selection AS S WITH (NOLOCK) 
			INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
			INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID 
			INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID 
			INNER JOIN dbo.SubmissionMaster AS SBM WITH (NOLOCK) ON SBM.SubmissionID = ST.SubmissionID
			INNER JOIN dbo.RequirementMaster AS RM  WITH (NOLOCK) ON  RM.RequirementID = S.RequirementID				
			LEFT JOIN CandidatePortal PM ON PM.CandidateID = S.CandidateID			
		WHERE S.RequirementID = @RequirementID AND RM.ClientID = @ClientID AND  PM.PortalID IS NOT NULL
		GROUP BY PM.PortalID,ISNULL(PM.PortalName,'')  		
		ORDER BY [Count] DESC		 
END		
BEGIN
IF @CandidateType = 'All'

	SELECT  
		 PM.PortalID AS Id
		,ISNULL(PM.PortalName,'') AS Label
		,Count(Rmatch.CandidateID) AS [Count]
	FROM Candidatemaster Cand
		INNER JOIN Resumematch Rmatch WITH (NOLOCK) 
			ON Rmatch.CandidateID = cand.CandidateID
		INNER JOIN Requirementmaster REQ WITH (NOLOCK) 
			ON REQ.RequirementID = Rmatch.RequirementID
		LEFT JOIN CandidatePortal PM 
			ON PM.CandidateID = Cand.CandidateID
		WHERE REQ.RequirementID = @RequirementID AND REQ.ClientID = @ClientID AND  PM.PortalID IS NOT NULL
		GROUP BY PM.PortalID,ISNULL(PM.PortalName,'')  
		
UNION ALL

SELECT  
		 PM.PortalID AS Id
		,ISNULL(PM.PortalName,'') AS Label
		,Count(S.CandidateID) AS [Count]	
		FROM dbo.Selection AS S WITH (NOLOCK) 
			INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
			INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID 
			INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID 
			INNER JOIN dbo.SubmissionMaster AS SBM WITH (NOLOCK) ON SBM.SubmissionID = ST.SubmissionID
			INNER JOIN dbo.RequirementMaster AS RM  WITH (NOLOCK) ON  RM.RequirementID = S.RequirementID				
			LEFT JOIN CandidatePortal PM ON PM.CandidateID = S.CandidateID			
		WHERE S.RequirementID = @RequirementID AND RM.ClientID = @ClientID AND  PM.PortalID IS NOT NULL
		GROUP BY PM.PortalID,ISNULL(PM.PortalName,'')  
		
		ORDER BY [Count] DESC	
	 
END	 
	  SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
    END CATCH;
END

GO

