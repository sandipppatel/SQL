CREATE PROCEDURE [Usp_Get_PhoneTypeMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 28-01-2016
	-- Description	: PhoneTypeMaster for individual PhoneTypeID
	--Parameters	: Exec [Usp_Get_PhoneTypeMaster] @PhoneTypeID=1
	-- =============================================
	@PhoneTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT PhoneTypeID
			,PhoneTypeText
		FROM PhoneTypeMaster WITH (NOLOCK)
		WHERE PhoneTypeID = @PhoneTypeID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

