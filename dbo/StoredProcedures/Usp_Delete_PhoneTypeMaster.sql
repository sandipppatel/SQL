CREATE PROCEDURE [Usp_Delete_PhoneTypeMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 28-01-2016
	-- Description	: Delete PhoneTypeMaster for individual 
	--Parameters	: Exec [Usp_Delete_PhoneTypeMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@PhoneTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM PhoneTypeMaster WITH (NOLOCK)
				WHERE PhoneTypeID = @PhoneTypeID
				)
		BEGIN
			DELETE
			FROM PhoneTypeMaster
			WHERE PhoneTypeID = @PhoneTypeID

			SET @ID = @PhoneTypeID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

