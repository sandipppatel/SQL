

CREATE PROCEDURE [dbo].[Beta_usp_Is_CountryExistInRequirementThresholdConfig]
	-- =============================================
	-- Author       : Drashti Patel
	-- Create date	: 12/11/2025
	-- Description	: get CountryExist for check remote validation at RequirementThresholdConfig
	-- Parameters	: Exec [Beta_usp_Is_CountryExistInRequirementThresholdConfig] 1,1
	-- =============================================
	 @RequirementThresholdConfigMasterID INT = 0
	,@CountryID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
			SELECT RequirementThresholdConfigMasterID FROM RequirementThresholdConfigMaster WITH(NOLOCK)
				WHERE CountryID=@CountryID AND IsActive = 1
					  AND RequirementThresholdConfigMasterID<>@RequirementThresholdConfigMasterID
			
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling		
	END CATCH;
END

GO

