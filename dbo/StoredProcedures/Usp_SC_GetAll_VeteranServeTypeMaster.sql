

CREATE PROCEDURE [Usp_SC_GetAll_VeteranServeTypeMaster]
-- =============================================
-- Author:		Aravindhan
-- Create date: 10-Nov-2022
-- Description: Get all Veteran Disclosure Master
-- EXEC Usp_SC_GetAll_VeteranServeTypeMaster
-- Modeified  order BY  on 05-12-2022 By Aravindhan 
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
			VeteranServeID
			,VeteranServeText
	  FROM VeteranServeMaster WITH(NOLOCK) ORDER BY VeteranServeText  ASC
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

