
CREATE PROCEDURE  [USP_SC_Delete_ScheduledInterview] 
-- =============================================
-- Author:		Sunil Patel
-- Create date: 20th May 2022
-- Description:	Cancel Schedule Interview
-- EXEC USP_SC_Delete_ScheduledInterview 1,1
-- =============================================
@InterviewID INT = 0,
@InterviewDetailID INT = 0
AS
BEGIN	
	SET NOCOUNT ON;
	BEGIN TRY

		BEGIN TRANSACTION

		 -- UPDATE InterviewMaster SET InterviewResultId=5 WHERE InterviewID=@InterviewID
		  UPDATE InterviewDetail SET InterviewResultId=5 WHERE InterviewID=@InterviewID and InterviewDetailID=@InterviewDetailID

		  DELETE FROM InterviewTimeSlotTxn WHERE InterviewID=@InterviewID

		  SELECT @@TRANCOUNT

		COMMIT TRANSACTION		
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;

    
END

GO

