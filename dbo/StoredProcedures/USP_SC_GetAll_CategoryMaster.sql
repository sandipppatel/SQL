

CREATE PROCEDURE [USP_SC_GetAll_CategoryMaster]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 18th April 2022
-- Description: Get all Category master list
-- EXEC USP_SC_GetAll_CategoryMaster
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	  SELECT 
      [CategoryID],
	  [CategoryName]	
	  FROM [CategoryMaster] WITH(NOLOCK)
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

