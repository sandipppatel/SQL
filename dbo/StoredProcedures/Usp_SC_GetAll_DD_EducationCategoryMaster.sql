
CREATE PROCEDURE [Usp_SC_GetAll_DD_EducationCategoryMaster]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 21-08-2023
-- Description:	Get education category for dropdown
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY  
		SELECT 
		  CAST(EducationCategoryID AS NVARCHAR(MAX)) AS value
		 ,EducationCategoryText AS text
		FROM EducationCategoryMaster WITH(NOLOCK)
		WHERE IsActive = 1
			ORDER BY EducationCategoryID;
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

