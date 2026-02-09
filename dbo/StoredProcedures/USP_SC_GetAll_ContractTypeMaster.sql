
CREATE PROCEDURE [USP_SC_GetAll_ContractTypeMaster]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 5th April 2022
-- Description: Get all Contract Type master list
-- EXEC USP_SC_GetAll_ContractTypeMaster
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	  SELECT 
      [ContractTypeID],
	  [ContractTypeText]	
	  FROM [ContractTypeMaster] WITH(NOLOCK)
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

