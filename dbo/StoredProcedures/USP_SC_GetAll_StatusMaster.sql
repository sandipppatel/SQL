

CREATE PROCEDURE [USP_SC_GetAll_StatusMaster]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 18th April 2022
-- Description: Get all status master list
-- EXEC USP_SC_GetAll_StatusMaster
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	  SELECT 
      [StatusID],
	  [StatusName]	
	  FROM [StatusMaster] WITH(NOLOCK)
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

