
CREATE PROCEDURE [Beta_usp_Delete_NoisyWordMaster]
	-- =============================================
	-- Author: Haresh Kyada
	-- Create date	: 19-04-2018
	-- Description	: Delete NoisyWordMaster for individual 
	-- Parameters	: Exec [Usp_Delete_NoisyWordMaster] @CityID = 1	
	-- =============================================
	@CompanyID TINYINT
	,@NoisyWordID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM NoisyWordMaster
				WHERE NoisyWordID = @NoisyWordID AND CompanyID=@CompanyID
				)
			BEGIN
				DELETE
				FROM NoisyWordMaster
				WHERE NoisyWordID = @NoisyWordID AND CompanyID=@CompanyID

				SET @ID = @NoisyWordID
			END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

