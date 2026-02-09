

CREATE PROCEDURE [Beta_usp_Get_ClientDiscount]
	-- =============================================
	--Author		: HARESH KYADA
	--Created On	: 09/22/2017
	-- Description	: ClientDiscount for individual ClientDiscountID
	--Parameters	: Exec [Usp_Get_ClientDiscount] @ClientDiscountID=1
	-- =============================================
	@CompanyID TINYINT=NULL
	,@ClientDiscountID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientDiscountID
			,DiscountTypeID
			,ClientID
			,DiscountPercentage
			,CreatedBy
			,CreatedDate
			,ModifiedBy
			,ModifiedDate
		FROM ClientDiscount WITH (NOLOCK)
		WHERE CompanyID=@CompanyID AND ClientDiscountID = @ClientDiscountID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

