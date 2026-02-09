
CREATE PROCEDURE [Usp_SC_GetAll_DD_BusinessTypeMaster]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 21-08-2023
-- Description:	get all business type for dropdown
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY 
		SELECT 
		  CAST(BusinessTypeID AS NVARCHAR(MAX)) AS value
		 ,BusinessTypeText AS text
		FROM BusinessTypeMaster WITH(NOLOCK)
		WHERE IsActive = 1
			ORDER BY BusinessTypeID;
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

