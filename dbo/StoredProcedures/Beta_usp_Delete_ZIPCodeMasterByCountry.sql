


CREATE PROCEDURE [Beta_usp_Delete_ZIPCodeMasterByCountry]
	-- =============================================
	-- Author		: Kruti Tur
	-- Create date	: 23/02/2023
	-- Description	: Delete ZIPCodeMaster for individual 
	--Parameters	: Exec [Beta_usp_Delete_ZIPCodeMasterByCountry]  25
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@ZIPCodeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		--DECLARE @ID INT
		
		IF EXISTS (
				SELECT 1
				FROM ZIPCodeMaster WITH (NOLOCK)
				WHERE ZIPCodeID = @ZIPCodeID AND CompanyID=@CompanyID
				)
		BEGIN
			
			DELETE
			FROM ZIPCodeMaster
			WHERE ZIPCodeID = @ZIPCodeID AND CompanyID=@CompanyID

			--SET @ID = @ZIPCodeID
		END

		SELECT @ZIPCodeID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

