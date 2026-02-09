
CREATE PROCEDURE [Usp_SC_GetAll_DD_ProviderCategoryMaster]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 21-08-2023
-- Description:	Get provider category for dropdown
-- =============================================
AS  
BEGIN
SET NOCOUNT ON;
	BEGIN TRY  
		SELECT 
		  CAST(ProviderCategoryID AS NVARCHAR(MAX)) AS value
		 ,ProviderCategoryText AS text
		FROM ProviderCategoryMaster WITH(NOLOCK)
		WHERE IsActive = 1
			ORDER BY ProviderCategoryID;
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

