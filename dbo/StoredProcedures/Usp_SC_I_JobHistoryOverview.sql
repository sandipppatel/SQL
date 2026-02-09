
  
  
CREATE PROCEDURE [Usp_SC_I_JobHistoryOverview]  
-- =============================================  
-- Author:  Vishakha Thorave  
-- Create date: 10-octomber-2022  
-- Description: Get candidateNotes By CandidateID  
-- EXEC Usp_SC_I_JobHistoryOverview   
-- =============================================   
@MultipleSelectionID  INT = 0,  
@CurrentStage VARCHAR(100) = null,  
@UserID  INT = 0,  
@Comment VARCHAR(255) = null  
AS  
BEGIN  
SET NOCOUNT ON;  
 BEGIN TRY  
	IF NOT EXISTS (
		SELECT 1 
		FROM UserMaster WITH (NOLOCK) 
		WHERE UserID = @UserID
		)
		BEGIN
			-- Set default/fallback value
			SET @UserID = 55;
		END

      INSERT INTO JobHistoryOverview   
   (MultipleSelectionID,  
      CurrentStage,  
      UserID,  
      CreatedDate,  
      Comment)  
   values  
   (  
   @MultipleSelectionID,  
      @CurrentStage,  
      @UserID,  
   GETDATE(),  
      @Comment  
   )  
 END TRY  
 BEGIN CATCH   
     EXEC uspErrorHandling;  
 END CATCH;  
SET NOCOUNT OFF;  
END

GO

