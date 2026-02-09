

CREATE PROCEDURE [Beta_usp_GetAll_FollowUpStageMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 06/17/2019
-- Description	: Get All Record of dbo.FollowUpStageMaster
-- =============================================
	@CompanyID TINYINT=1	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT FollowUpStageID,FollowUpStageText FROM FollowUpStageMaster WITH(NOLOCK)
		WHERE CompanyID=@CompanyID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

