
-- =============================================
-- Author:		Ravisha Joshi
-- Create date: 6-Feb-2024
-- Description: Get SurveyTypeMaster by SurveyTypeMasterId
-- EXEC command: exec Usp_SC_GetSurveyTypeMaster 1
-- =============================================
CREATE PROCEDURE [Usp_SC_GetSurveyTypeMasterBySurveyType]
@SurveyTypeMasterId AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 SELECT SurveyTypeMasterId
				,TenantMasterId
				,CompanyId
				,SurveyTypeName
				,IsActive
				,CreatedBy
				,CreatedDate
				,ModifyBy	
		  FROM [dbo].SurveyTypeMaster WITH(NOLOCK)
		  WHERE SurveyTypeMasterId = @SurveyTypeMasterId
	END TRY
	BEGIN CATCH
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

