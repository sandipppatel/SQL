
CREATE PROCEDURE [Usp_SC_GetAll_DD_RegionServedMaster]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 21-08-2023
-- Description:	Get region served for dropdown
-- =============================================
AS   
BEGIN
SET NOCOUNT ON;
	BEGIN TRY  
		SELECT 
		  CAST(RegionServedID AS NVARCHAR(MAX)) AS value
		 ,RegionServedText AS text
		FROM RegionServedMaster WITH(NOLOCK)
		WHERE IsActive = 1
			ORDER BY RegionServedID;
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

