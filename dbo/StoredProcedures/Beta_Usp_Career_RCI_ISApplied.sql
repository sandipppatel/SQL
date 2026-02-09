
CREATE PROCEDURE [Beta_Usp_Career_RCI_ISApplied]
--================================================
--	Author		: Drashti Patel
--	Created On	: 22nd March 2019
--	Description	: [Beta_Usp_Career_RCI_ISApplied]

/*
	Parameters	:exec [Beta_Usp_Career_RCI_ISApplied] 			
*/

--================================================
@CandidateID   INT = 0,
@RequirementID INT = 0
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             SELECT SelectionID
             FROM Selection WITH (NOLOCK)
             WHERE RequirementID = @RequirementID
                   AND CandidateID = @CandidateID;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             SELECT 0;
         END CATCH;
     END;

GO

