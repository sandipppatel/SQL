

CREATE PROCEDURE [Beta_usp_Delete_VendorTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete VendorTypeMaster for individual 
	--Parameters	: Exec [Usp_Delete_VendorTypeMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@VendorTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM VendorTypeMaster WITH (NOLOCK)
				WHERE VendorTypeID = @VendorTypeID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM VendorTypeMaster
			WHERE VendorTypeID = @VendorTypeID AND CompanyID=@CompanyID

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

