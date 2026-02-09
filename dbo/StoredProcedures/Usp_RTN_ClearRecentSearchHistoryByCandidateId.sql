

CREATE PROCEDURE [Usp_RTN_ClearRecentSearchHistoryByCandidateId]

/*
Author	  : Sandip Patel
Date		  : 22 - Oct - 2018
Description : Delete Search History from table by given candidateId.

EXEC  [dbo].[Usp_RTN_ClearRecentSearchHistoryByCandidateId] 
*/

@CandidateID INT = NULL
AS
     BEGIN
         BEGIN TRY
             BEGIN TRANSACTION;
             IF EXISTS
             (
                 SELECT 1
                 FROM [dbo].[CandidateSearchHistory] WITH(NOLOCK)
                 WHERE [CandidateID] = @CandidateID
             )
                 BEGIN
                     DELETE FROM [dbo].[CandidateSearchHistory]
                     WHERE [CandidateID] = @CandidateID;
                 END;
             COMMIT TRANSACTION;
             IF @@TRANCOUNT = 0
                 BEGIN
                     SELECT *
                     FROM dbo.UDF_GetSPStatusAndMessage(1, 188);
                     RETURN;
                 END;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 ROLLBACK TRANSACTION;
             EXEC uspErrorHandling;
             SELECT *
             FROM dbo.UDF_GetSPStatusAndMessage(0, 187);
         END CATCH;
     END;

GO

