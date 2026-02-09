
CREATE PROCEDURE [Usp_SC_IU_JobHistoryOverview]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 28 SEPT 2022
-- Description	: Insert the log for job history
-- =============================================
@MultipleSelectionID   INT = 0,
@CurrentStage VARCHAR(250),
@UserID   INT = 0,
@CreatedDate DATETIME=NULL,
@Comment VARCHAR(MAX)
AS
     BEGIN
         BEGIN TRY
             INSERT INTO JobHistoryOverview(MultipleSelectionID,CurrentStage,UserID,CreatedDate,Comment)
			 VALUES(@MultipleSelectionID,@CurrentStage,@UserID,ISNULL(@CreatedDate,GETDATE()),@Comment)
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

