


CREATE PROCEDURE [Beta_usp_Get_Client_DiscountPercentage]
-- =============================================
	--Author		: HARESH KYADA
	--Created On	: 09/22/2017
	--Description : Retrive the [usp_GetDiscountPercentageByClient]
--====================================================================
	@CompanyID TINYINT=NULL
	,@ClientID int=NULL
AS
BEGIN
	BEGIN TRY
		
		SELECT DiscountPercentage=CASE WHEN isnull(SUM(DiscountPercentage),0)>1 THEN 
				isnull(SUM(DiscountPercentage),0)/100
			ELSE 
				isnull(SUM(DiscountPercentage),0)
			END
		FROM ClientDiscount  WITH(NOLOCK) WHERE 
		CompanyID=@CompanyID AND ClientID=@ClientID
		
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

