

CREATE PROCEDURE [Usp_CandidateMatches_Pipeline_Candidate] 
/*
Author		: Haresh
Created On	: 27/11/2016
Description	: Get All Candidate on pipeline requirement
Parameters	: 
			EXEC  [dbo].[Usp_CandidateMatches_Pipeline_Candidate]
				@PipelineRequirementID=33640,
				@RequirementID=33624
*/
	@PipelineRequirementID INT = NULL
	,@RequirementID INT = NULL
	

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

			SELECT s.CandidateID FROM Selection s WITH(NOLOCK) 
						INNER JOIN SingleSelection ss WITH(NOLOCK) ON  ss.SelectionID=s.SelectionID
						INNER JOIN MultipleSelection ms WITH(NOLOCK) ON  ms.SelectionID=s.SelectionID
						INNER JOIN SubmissionTXN st WITH(NOLOCK) ON  st.MultipleSelectionID=ms.MultipleSelectionID
						LEFT JOIN SubmissionConfirmedDetail  SD WITH(NOLOCK) ON sd.SelectionID=s.SelectionID
					WHERE s.RequirementID=@PipelineRequirementID and ms.ActionTaken=3
					AND NOT EXISTS(SELECT candidateID FROM Selection   si WHERE si.CandidateID=s.CandidateID and  requirementID=@RequirementID)
					AND NOT EXISTS(SELECT 1 FROM vw_HiredCandidateList hc  WITH(NOLOCK) Where hc.CandidateID = s.CandidateID)
				
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

