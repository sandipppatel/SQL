CREATE PROCEDURE [Usp_GetAll_ClientDiscountByclient]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 25-Jan-16
	-- Description	: Get All Record of dbo.ClientDiscount
	--Parameters	: Exec [Usp_GetAll_ClientDiscount] 
	-- =============================================
	@ClientID INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientDiscountID
			,CD.DiscountTypeID
			,ClientID
			,DiscountPercentage
			,DTM.DiscountTypeText
		FROM ClientDiscount CD WITH (NOLOCK)
			INNER JOIN DiscountTypeMaster DTM WITH (NOLOCK)
				ON DTM.DiscountTypeID=CD.DiscountTypeID
		WHERE ClientID=@ClientID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

