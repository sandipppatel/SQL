
CREATE PROCEDURE [Usp_SC_GetAll_VeteranStatusMaster]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 30 AUG 2020
-- Description: Get all Veteran Status Master
-- EXEC Usp_SC_GetAll_VeteranStatusMaster
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
			VeteranStatusID
			,VeteranStatusText			
	  FROM VeteranStatusMaster WITH(NOLOCK)
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

