-- =============================================
-- Author:		Ravisha Joshi
-- Create date: 07-Feb-2024
-- Description:	Get all survey master by survey type
-- EXEC Usp_GetAll_SurveyMaster_ByType 1
-- =============================================
CREATE PROCEDURE [Usp_GetAll_SurveyMaster_ByType]
@SurveyTypeMasterId AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 SELECT 
		 sm.SurveyMasterId, 
		 sm.CompanyId,
		 sm.SurveyTypeMasterId,
		 sm.Name,
		 sm.Description
			FROM 
			SurveyMaster sm WITH(NOLOCK)
		 WHERE sm.SurveyTypeMasterId = @SurveyTypeMasterId --AND sm.IsActive = 1
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

