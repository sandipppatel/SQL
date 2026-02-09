
CREATE PROCEDURE [Usp_SC_GetAll_DD_SupportLevelMaster]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 21-08-2023
-- Description:	Get support level for dropdown
-- =============================================
AS    
BEGIN
SET NOCOUNT ON;
	BEGIN TRY  
		SELECT 
		  CAST(SupportLevelID AS NVARCHAR(MAX)) AS value
		 ,SupportLevelText AS text
		FROM SupportLevelMaster WITH(NOLOCK)
		WHERE IsActive = 1
			ORDER BY SupportLevelID;
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

