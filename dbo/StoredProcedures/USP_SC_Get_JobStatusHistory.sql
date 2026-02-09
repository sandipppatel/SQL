
CREATE PROCEDURE [USP_SC_Get_JobStatusHistory]
-- =============================================
--Author		: Aravindhan R 
--Created On	: 19th May 2022
--Description	: Job Status History
--Parameters	: EXEC [dbo].[USP_SC_Get_JobStatusHistory]	@CandidateID=10791,@RequirementID = 3758
-- =============================================
@CandidateID INT =null,	
@RequirementID INT = null 
AS
BEGIN
	BEGIN TRY		
		SET NOCOUNT ON
		SELECT		 
			 S.RequirementID
			,S.CandidateID
			,MS.SelectionID	
			,MS.MultipleSelectionID
			,MS.ActionTaken								
			,AM.ActionName		
			,MS.ActionTakenDate								
			FROM MultipleSelection MS WITH(NOLOCK)
			INNER JOIN Selection S WITH(NOLOCK)
				ON S.SelectionID=MS.SelectionID					
			INNER JOIN ActionMaster AM WITH(NOLOCK)
				ON AM.ActionID=MS.ActionTaken						
			WHERE ActionTaken IN (3,4,5,6,7,9,10) AND			  
			 S.RequirementID = @RequirementID and S.CandidateID = @CandidateID 
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

