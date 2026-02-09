
CREATE PROCEDURE [Usp_SC_GetAll_DD_GovtAgencyCategoryMaster]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 21-08-2023
-- Description:	Get government agency category for dropdown
-- =============================================
AS 
BEGIN
SET NOCOUNT ON;
	BEGIN TRY  
		SELECT 
		  CAST(GovtAgencyCategoryID AS NVARCHAR(MAX)) AS value
		 ,GovtAgencyCategoryText AS text
		FROM GovtAgencyCategoryMaster WITH(NOLOCK)
		WHERE IsActive = 1
			ORDER BY GovtAgencyCategoryID;
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

