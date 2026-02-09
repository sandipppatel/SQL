
CREATE PROCEDURE [Usp_SC_Get_TenantMasterBySurveyType]
-- =============================================
-- Author:		Ravisha Joshi
-- Create date: 22-Feb-2024
-- EXEC [Usp_SC_Get_TenantMasterBySurveyType] 1
-- =============================================
@SurveyTypeMasterId AS INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		SELECT
			TM.TenantMasterId
		   ,TM.SiteName
		   ,TM.FolderName
		   ,TM.Host
		   ,TM.Description
		   ,TM.CompanyId
		   ,TM.ClientId
		   ,TM.CountryId
		   ,TM.PrimaryColor
		   ,TM.SecondaryColor
		   ,TM.IsActive
		   ,TM.CommunityClientId
		   ,TM.DomainDirectory
		FROM [dbo].[TenantMaster] TM WITH (NOLOCK)
		INNER JOIN SurveyTypeMaster STM WITH(NOLOCK) 
			ON STM.TenantMasterId = TM.TenantMasterID
		WHERE STM.SurveyTypeMasterId = @SurveyTypeMasterId

	END TRY
	BEGIN CATCH 
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

