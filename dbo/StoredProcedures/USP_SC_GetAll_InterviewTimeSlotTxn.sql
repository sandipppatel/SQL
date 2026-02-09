
CREATE PROCEDURE [USP_SC_GetAll_InterviewTimeSlotTxn]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 12th May 2022
-- Description: Get all scheduled interview list
-- EXEC USP_SC_GetAll_InterviewTimeSlotTxn 2200
-- =============================================
@InterviewID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	  SELECT 
      InterviewTimeSlotTxnID,InterviewDateTime,InterviewStartTime,InterviewEndTime
	  FROM [InterviewTimeSlotTxn] WITH(NOLOCK)
	  WHERE InterviewID = @InterviewID
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

