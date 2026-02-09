CREATE PROCEDURE [Usp_Get_VendorTypeMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 22-01-2016
	-- Description	: VendorTypeMaster for individual VendorTypeID
	--Parameters	: Exec [Usp_Get_VendorTypeMaster] @VendorTypeID=1
	-- =============================================
	@VendorTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT VendorTypeID
			,VendorTypeText
		FROM VendorTypeMaster WITH (NOLOCK)
		WHERE VendorTypeID = @VendorTypeID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

