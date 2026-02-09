
CREATE PROCEDURE [Usp_SC_GetAll_DisabilityMaster]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 30 AUG 2020
-- Description: Get all Disability Master
-- EXEC Usp_SC_GetAll_DisabilityMaster
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
			DisabilityID
			,DisabilityText
	  FROM DisabilityMaster WITH(NOLOCK)
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

