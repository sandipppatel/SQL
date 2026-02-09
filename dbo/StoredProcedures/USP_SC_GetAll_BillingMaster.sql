

CREATE PROCEDURE [USP_SC_GetAll_BillingMaster]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 18th April 2022
-- Description: Get all billing master list
-- EXEC USP_SC_GetAll_BillingMaster
-- =============================================
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;		
		SELECT
			PayRateTypeID		   
		   ,PayRateTypeText	   
		FROM PayRateTypeMaster WITH (NOLOCK) 
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
END;

GO

