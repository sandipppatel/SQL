

CREATE PROCEDURE [Beta_usp_GetAll_ClientDiscount]
	-- =============================================
	--Author		: HARESH KYADA
	--Created On	: 09/22/2017
	--Description	: Get All Record of dbo.ClientDiscount
	--Parameters	: Exec [Usp_GetAll_ClientDiscount] 
	-- =============================================
	@CompanyID TINYINT=NULL
	,@ClientID INT = 0	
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
		WHERE CD.CompanyID=@CompanyID AND ClientID=@ClientID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

