
CREATE PROCEDURE [Usp_SC_GetAll_EthnicityTypeMaster]
-- =============================================
-- Author:		Aravindhan
-- Create date: 10-Nov-2022
-- Description: Get all Veteran Disclosure Master
-- EXEC: Usp_SC_GetAll_EthnicityTypeMaster
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
			EthnicityID
		    ,EthnicityText
	  FROM EthnicityMaster WITH(NOLOCK)
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

