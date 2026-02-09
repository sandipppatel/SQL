

CREATE PROCEDURE [USP_SC_GetAll_VisaMaster]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 18th April 2022
-- Description: Get all Visa master list
-- EXEC USP_SC_GetAll_VisaMaster 1
-- =============================================
@CountryID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	  SELECT 
      [VisaID],
	  [VisaName]	
	  FROM [VisaMaster] WITH(NOLOCK)
	  WHERE CountryID = @CountryId
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

