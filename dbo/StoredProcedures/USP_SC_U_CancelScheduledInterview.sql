
CREATE PROCEDURE [USP_SC_U_CancelScheduledInterview] 
-- =============================================
-- Author:		Sunil Patel
-- Create date: 20th May 2022
-- Description:	Cancel Schedule Interview
-- EXEC USP_SC_U_CancelScheduledInterview 1
-- =============================================
@InterviewID INT = 0
AS
BEGIN	
	SET NOCOUNT ON;
	BEGIN TRY
		  UPDATE InterviewMaster SET InterviewAppeal=3 WHERE InterviewID=@InterviewID
		  UPDATE InterviewDetail SET InterviewAppeal=3 WHERE InterviewID=@InterviewID
		  SELECT @@TRANCOUNT
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;

    
END

GO

