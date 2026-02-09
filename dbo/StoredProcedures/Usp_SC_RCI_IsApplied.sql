
CREATE PROCEDURE[Usp_SC_RCI_IsApplied]
--================================================
--	Author		: Haresh
--	Created On	: 06/05/2016
--	Description	: [Usp_SC_RCI_IsApplied]

/*
	Parameters	:exec Usp_SC_RCI_IsApplied 			
*/

--================================================
@ID            INT = 0,
@RequirementID INT = 0
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             IF EXISTS
             (
                 SELECT JobActivityTypeID
                 FROM CandidateRequirementActivityTxn WITH (nolock)
                 WHERE RequirementID = @RequirementID
                       AND CandidateID = @ID
                       AND JobActivityTypeID = 1
             ) OR EXISTS  (
                 SELECT 1 FROM Selection sa WITH (NOLOCK) 
					   INNER JOIN MultipleSelection MS WITH(NOLOCK) ON SA.SelectionID = ms.SelectionID AND MS.ActionTaken in(2,3)
					   INNER JOIN SingleSelection SS WITH(NOLOCK) ON SA.SelectionID = SS.SelectionID
					   LEFT join SubmissionTxn ST WITH(NOLOCK) ON ST.MultipleSelectionID = ms.MultipleSelectionID
					   LEFT JOIN SubmissionMaster SM WITH(NOLOCK) ON SM.SubmissionID = ST.SubmissionID
					   LEFT JOIN CandidateSelfApplied CSA WITH(NOLOCK) ON CSA.MultipleSelectionID = MS.MultipleSelectionID	
				 WHERE sa.CandidateID = @ID AND sa.RequirementID = @RequirementID 
				 AND (CSA.AppliedByCandidate = 1 OR SM.IsRTS = 1)                 
             )
                 BEGIN
                     SELECT 1;
                 END;
             ELSE
                 BEGIN
                     SELECT 0;
                 END;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             SELECT 0;
         END CATCH;
     END;

GO

