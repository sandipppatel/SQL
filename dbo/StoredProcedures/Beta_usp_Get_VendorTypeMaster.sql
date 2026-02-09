

CREATE PROCEDURE [Beta_usp_Get_VendorTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: VendorTypeMaster for individual VendorTypeID
	--Parameters	: Exec [Usp_Get_VendorTypeMaster] @VendorTypeID=1
	-- =============================================
	@CompanyID tinyint=1
	,@VendorTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT VendorTypeID
			,VendorTypeText
		FROM VendorTypeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	VendorTypeID = @VendorTypeID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

