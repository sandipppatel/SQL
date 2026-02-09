

CREATE PROCEDURE [Beta_usp_Get_PhoneTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: PhoneTypeMaster for individual PhoneTypeID
	--Parameters	: Exec [Usp_Get_PhoneTypeMaster] @PhoneTypeID=1
	-- =============================================
	@CompanyID tinyint=1
	,@PhoneTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT PhoneTypeID
			,PhoneTypeText
		FROM PhoneTypeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 PhoneTypeID = @PhoneTypeID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

