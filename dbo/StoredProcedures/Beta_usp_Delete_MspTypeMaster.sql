


CREATE PROCEDURE [Beta_usp_Delete_MspTypeMaster]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 21-Aug-2020
	-- Description	: Delete MspTypeMaster for individual 
	--Parameters	: Exec [Beta_usp_Delete_MspTypeMaster] 1,1	
	-- =============================================
	@CompanyID tinyint=1
	,@MspTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM MSPMaster
				WHERE MSPMasterID = @MspTypeID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM MSPMaster
			WHERE MSPMasterID = @MspTypeID AND CompanyID=@CompanyID

			SET @ID = @MspTypeID
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

