CREATE PROCEDURE [usp_RCI_ISSaved]
 --================================================
 --	Author		: Haresh Kyada
 --	Created On	: 04/03/2018
 --	Description	: [usp_RCI_ISSaved]
 
 /*
 	Parameters	:exec usp_RCI_ISSaved @ID = 18, @RequirementID = 13		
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

