CREATE PROCEDURE [usp_Get_PayRateTypeMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: PayRateTypeMaster for individual PayRateTypeID
	--Parameters	: Exec [Usp_Get_PayRateTypeMaster] @PayRateTypeID=1
	-- =============================================
	@PayRateTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT PayRateTypeID
			,PayRateTypeText
		FROM PayRateTypeMaster WITH (NOLOCK)
		WHERE PayRateTypeID = @PayRateTypeID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

