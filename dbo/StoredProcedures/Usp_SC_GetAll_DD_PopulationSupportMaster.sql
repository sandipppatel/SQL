
CREATE PROCEDURE [Usp_SC_GetAll_DD_PopulationSupportMaster]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 21-08-2023
-- Description:	Get population support for dropdown
-- =============================================
AS   
BEGIN
SET NOCOUNT ON;
	BEGIN TRY  
		SELECT 
		  CAST(PopulationSupportID AS NVARCHAR(MAX)) AS value
		 ,Description AS text
		FROM PopulationSupportMaster WITH(NOLOCK)
		WHERE IsActive = 1
			ORDER BY PopulationSupportID;
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

