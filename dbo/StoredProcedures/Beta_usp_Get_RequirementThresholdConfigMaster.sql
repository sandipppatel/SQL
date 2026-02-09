

CREATE PROCEDURE [dbo].[Beta_usp_Get_RequirementThresholdConfigMaster]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 11/21/2025
-- Description	: Get All Record of dbo.RequirementThresholdConfigMaster
--Parameters	: Exec [Beta_usp_Get_RequirementThresholdConfigMaster] 4
-- =============================================
	@RequirementThresholdConfigMasterID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT RTCM.[RequirementThresholdConfigMasterID]
		    ,RTCM.[CountryID]
		    ,RTCM.[ThresholdValue]
			,RTCM.[EffectiveDate]
		    ,RTCM.[IsActive]
		    ,RTCM.[CompanyID]
		    ,CuM.CurrencySymbol
			,CuM.[Name] AS CurrencyName
		FROM [dbo].[RequirementThresholdConfigMaster] RTCM WITH (NOLOCK)
			INNER JOIN CountryMaster CM WITH (NOLOCK) ON CM.CountryID = RTCM.CountryID
			INNER JOIN CurrencyMaster CuM WITH (NOLOCK) ON CuM.CountryID = CM.CountryID
		WHERE RequirementThresholdConfigMasterID = @RequirementThresholdConfigMasterID;

		SELECT RTClog.ModifiedDate, UM.DisplayUserName AS ModifiedBy, RTClog.ThresholdValue, RTClog.EffectiveDate 
			FROM [RequirementThresholdConfigLog] RTClog WITH (NOLOCK)
		INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RTClog.ModifiedBy
		WHERE RTClog.RequirementThresholdConfigMasterID = @RequirementThresholdConfigMasterID
		ORDER BY RTClog.ModifiedDate DESC
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

