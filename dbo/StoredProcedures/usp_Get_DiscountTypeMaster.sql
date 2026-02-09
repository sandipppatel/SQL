CREATE PROCEDURE [usp_Get_DiscountTypeMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Get Single Record of dbo.DiscountTypeMaster
-- Parameters	: Exec [usp_Get_DiscountTypeMaster] @DiscountTypeID=1
						
-- =============================================
 -- Parameters for DiscountTypeMaster Table
 @DiscountTypeID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				DiscountTypeID, 
  				DiscountTypeText
  		FROM dbo.DiscountTypeMaster WITH(NOLOCK)
  		WHERE DiscountTypeID= @DiscountTypeID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

