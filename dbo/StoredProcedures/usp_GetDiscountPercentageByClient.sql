CREATE PROCEDURE [usp_GetDiscountPercentageByClient]
/*
Author		: Haresh 
Updated NO  : 10/09/2015
Description : Retrive the [usp_GetDiscountPercentageByClient]
*/
	@ClientID int=NULL
AS
BEGIN
	BEGIN TRY
		
		SELECT DiscountPercentage=CASE WHEN isnull(SUM(DiscountPercentage),0)>1 THEN 
				isnull(SUM(DiscountPercentage),0)/100
			ELSE 
				isnull(SUM(DiscountPercentage),0)
			END
		FROM ClientDiscount  WITH(NOLOCK) where ClientID=@ClientID
		
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

