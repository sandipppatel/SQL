CREATE PROCEDURE [Usp_Delete_VendorTypeMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 22-01-2016
	-- Description	: Delete VendorTypeMaster for individual 
	--Parameters	: Exec [Usp_Delete_VendorTypeMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@VendorTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM VendorTypeMaster WITH (NOLOCK)
				WHERE VendorTypeID = @VendorTypeID
				)
		BEGIN
			DELETE
			FROM VendorTypeMaster
			WHERE VendorTypeID = @VendorTypeID

			SET @ID = @VendorTypeID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

