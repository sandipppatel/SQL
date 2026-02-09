

CREATE PROCEDURE [dbo].[Beta_usp_Delete_RequirementThresholdConfigMaster]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 11/24/2025
-- Description	: Get All Record of dbo.RequirementThresholdConfigMaster
--Parameters	: Exec [Beta_usp_Delete_RequirementThresholdConfigMaster] 1
-- =============================================
	@RequirementThresholdConfigMasterID INT = 0,
	@ModifiedBy INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM RequirementThresholdConfigMaster WITH (NOLOCK)
				WHERE RequirementThresholdConfigMasterID = @RequirementThresholdConfigMasterID
				)
		BEGIN
			UPDATE RequirementThresholdConfigMaster
				SET IsActive = 0
			WHERE RequirementThresholdConfigMasterID = @RequirementThresholdConfigMasterID

			SET @ID = @RequirementThresholdConfigMasterID

			IF(@ID>0)
				BEGIN
					INSERT INTO [dbo].[RequirementThresholdConfigLog]
					      ([RequirementThresholdConfigMasterID]
					      ,[ModifiedBy]
					      ,[ModifiedDate])
					VALUES
					      (@ID
					      ,@ModifiedBy
					      ,GETDATE())
				END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

