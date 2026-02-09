
CREATE PROCEDURE [USP_SC_GetAll_JobTypeTimeMaster]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 5th April 2022
-- Description: Get all JobType time master list
-- EXEC USP_SC_GetAll_JobTypeTimeMaster
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	  SELECT 
      [JobTypeTimeMasterID],
	  [JobTypeTimeText]	
	  FROM [JobTypeTimeMaster] WITH(NOLOCK)
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

