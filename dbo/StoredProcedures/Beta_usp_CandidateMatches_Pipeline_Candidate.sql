

CREATE PROCEDURE [Beta_usp_CandidateMatches_Pipeline_Candidate] 
/*
Author		: Haresh Kyada
Created On	: 11/16/2018
Description	: Get All Candidate on pipeline requirement
Parameters	: EXEC  [dbo].[Beta_usp_CandidateMatches_Pipeline_Candidate]
				@PipelineRequirementID=33640,
				@RequirementID=33624
*/
@PipelineRequirementID INT = NULL
,@RequirementID INT = NULL
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
			SELECT s.CandidateID FROM Selection s WITH(NOLOCK) 
			INNER JOIN SingleSelection ss WITH(NOLOCK) 
				ON  ss.SelectionID=s.SelectionID
			INNER JOIN MultipleSelection ms WITH(NOLOCK) 
				ON  ms.SelectionID=s.SelectionID
			INNER JOIN SubmissionTXN st WITH(NOLOCK) 
				ON  st.MultipleSelectionID=ms.MultipleSelectionID
			LEFT JOIN SubmissionConfirmedDetail  SD WITH(NOLOCK) 
				ON sd.SelectionID=s.SelectionID
			WHERE s.RequirementID=@PipelineRequirementID 
				AND ms.ActionTaken=3
				AND Ms.CompanyID=@CompanyID
				AND NOT EXISTS(SELECT candidateID FROM Selection si WITH(NOLOCK)
					WHERE si.CandidateID=s.CandidateID 
						AND  requirementID=@RequirementID)
				AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK) 
					WHERE hc.CandidateID = s.CandidateID)
				
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

