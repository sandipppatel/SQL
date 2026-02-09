
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 26-11-2021
-- Description:	Get all survey master by survey type
-- EXEC Usp_SC_GetAll_SurveyMaster_ByType 1
-- =============================================
CREATE PROCEDURE [Usp_SC_GetAll_SurveyMaster_ByType]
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
		 WHERE sm.SurveyTypeMasterId = @SurveyTypeMasterId AND sm.IsActive = 1
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

