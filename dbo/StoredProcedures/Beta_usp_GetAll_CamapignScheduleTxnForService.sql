
CREATE PROCEDURE [Beta_usp_GetAll_CamapignScheduleTxnForService]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 4th Jan 2021	
-- Description	: Get All Record of dbo.CamapignScheduleTxnForService
--Parameters	: Exec [Beta_usp_GetAll_CamapignScheduleTxnForService] 
-- =============================================
	@ISTCurrentTime DATETIME = NULL,
	@ESTCurrentTime DATETIME = NULL
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF(@ISTCurrentTime IS NOT NULL AND @ESTCurrentTime IS NOT NULL)
		BEGIN
		SELECT  CamapignScheduleTxnForServiceID,
				CampaignID,
				ScheduleDateTime,
				TimeZone,
				CreatedBy
		FROM CamapignScheduleTxnForService WITH (NOLOCK)
		WHERE IsActive = 1 AND IsProcessed = 0 AND 
		((TimeZone = 'EST' AND ScheduleDateTime <= @ESTCurrentTime) 
			OR 
		(TimeZone = 'IST' AND ScheduleDateTime <= @ISTCurrentTime));
		END

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

