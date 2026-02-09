

CREATE PROCEDURE [Beta_usp_Get_PayRateTypeMaster]
	-- =============================================
	-- Author :HARESH KYADA 
	-- Create date	: 09/13/2017
	-- Description	: PayRateTypeMaster for individual PayRateTypeID
	--Parameters	: Exec [Usp_Get_PayRateTypeMaster] @PayRateTypeID=1
	-- =============================================
	@CompanyID tinyint=1
	,@PayRateTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT PayRateTypeID
			,PayRateTypeText
		FROM PayRateTypeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 PayRateTypeID = @PayRateTypeID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

