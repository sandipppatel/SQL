

CREATE PROCEDURE [Beta_usp_Delete_ZIPCodeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete ZIPCodeMaster for individual 
	--Parameters	: Exec [Usp_Delete_ZIPCodeMaster] 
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

