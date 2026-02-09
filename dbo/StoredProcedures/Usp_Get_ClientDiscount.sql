CREATE PROCEDURE [Usp_Get_ClientDiscount]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: ClientDiscount for individual ClientDiscountID
	--Parameters	: Exec [Usp_Get_ClientDiscount] @ClientDiscountID=1
	-- =============================================
	@ClientDiscountID INT = 0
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
		WHERE ClientDiscountID = @ClientDiscountID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

