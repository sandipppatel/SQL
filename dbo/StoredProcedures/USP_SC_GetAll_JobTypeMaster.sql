

CREATE PROCEDURE [USP_SC_GetAll_JobTypeMaster]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 18th APril 2022
-- Description: Get all JobType master list
-- EXEC USP_SC_GetAll_JobTypeMaster
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	  SELECT 
      [JobTypeID],
	  [JobTypeText]	
	  FROM [JobTypeMaster] WITH(NOLOCK)
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

