
CREATE PROCEDURE [Beta_Usp_Career_IU_CandidateRequirementActivityTxn]
-- =============================================
-- Author		: Drashti Patel  (NoChange with sp usp_RTN_IU_CandidateRequirementActivityTxn)
-- Create date	: 11-12-2017 
-- Description	: Insert/update [CandidateRequirementActivityTxn], Candidate apply, save and share the specific job and it's records maintain in his account.
-- =============================================
-- Add the parameters for the stored procedure here		
--DECLARE		  
@CandidateID       INT = 0,
@RequirementID     INT = 0,
@JobActivityTypeID INT = 0
AS
     BEGIN
         BEGIN TRY
             ---SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             IF(@CandidateID > 0
                AND @CandidateID IS NOT NULL)
               AND (@RequirementID > 0
                    AND @RequirementID IS NOT NULL)
               AND NOT EXISTS
             (
                 SELECT 1
                 FROM [dbo].[CandidateRequirementActivityTxn]
                 WHERE CandidateID = @CandidateID
                       AND RequirementID = @RequirementID
                       AND JobActivityTypeID = CAST(@JobActivityTypeID AS TINYINT)
                       AND JobActivityTypeID NOT IN(3)
             )
                 BEGIN ----------  Insert record

                     IF(EXISTS
                       (
                           SELECT 1
                           FROM [dbo].[CandidateRequirementActivityTxn]
                           WHERE CandidateID = @CandidateID
                                 AND RequirementID = @RequirementID
                                 AND JobActivityTypeID IN(2)
                       )
                     AND CAST(@JobActivityTypeID AS TINYINT) = 0)
                         BEGIN
                             DELETE FROM [dbo].[CandidateRequirementActivityTxn]
                             WHERE CandidateID = @CandidateID
                                   AND RequirementID = @RequirementID
                                   AND JobActivityTypeID IN(2);
                             SELECT *
                             FROM dbo.UDF_GetSPStatusAndMessage(1, 222);
                             RETURN;
                         END;
                     ELSE
                         BEGIN
                             INSERT INTO [dbo].[CandidateRequirementActivityTxn]
                             ([CandidateID],
                              [RequirementID],
                              [JobActivityTypeID],
                              [JobActivityDate]
                             )
                             VALUES
                             (@CandidateID,
                              @RequirementID,
                              CAST(@JobActivityTypeID AS TINYINT),
                              GETDATE()
                             );
                         END;
                     SET @ID = IDENT_CURRENT('CandidateRequirementActivityTxn');
                     IF @JobActivityTypeID = 1
                         BEGIN
                             EXEC [dbo].[usp_RTN_CandidateApplyOnJob]
                                  @RequirementIDs = @RequirementID,
                                  @CandidateIDs = @CandidateID;
                         END;
                     SELECT *
                     FROM dbo.UDF_GetSPStatusAndMessage
                     (1,
                      CASE
                          WHEN @JobActivityTypeID = 1
                          THEN 210
                          WHEN @JobActivityTypeID = 2
                          THEN 211
                          WHEN @JobActivityTypeID = 3
                          THEN 212
                          WHEN @JobActivityTypeID = 4
                          THEN 218
                      END
                     );
                 END;
             ELSE
                 BEGIN
                     SELECT *
                     FROM dbo.UDF_GetSPStatusAndMessage
                     (1,
                      CASE
                          WHEN @JobActivityTypeID = 1
                          THEN 213
                          WHEN @JobActivityTypeID = 2
                          THEN 214
                          WHEN @JobActivityTypeID = 4
                          THEN 219
                      END
                     );
                     RETURN;
                 END;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
             SELECT *
             FROM dbo.UDF_GetSPStatusAndMessage(0, 215);
         END CATCH;
     END;

GO

