
CREATE PROCEDURE[Usp_SC_RCI_IsSaved]
--================================================
--	Author		: Vaibhavi
--	Created On	: 05/02/2018
--	Description	: Usp_SC_RCI_IsSaved

/*
	Parameters	:exec Usp_SC_RCI_IsSaved @ID = 18, 	@RequirementID = 13		
*/

--================================================
@ID            INT = 0,
@RequirementID INT = 0
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             IF(EXISTS
               (
                   SELECT 1
                   FROM [dbo].[CandidateRequirementActivityTxn]
                   WHERE CandidateID = @ID
                         AND RequirementID = @RequirementID
                         AND JobActivityTypeID IN(2)
               ))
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

