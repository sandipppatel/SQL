


CREATE PROCEDURE [Beta_usp_Get_DiscountTypeMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.DiscountTypeMaster
	-- Parameters	: Exec [usp_Get_DiscountTypeMaster] @DiscountTypeID=1
						
-- =============================================
 -- Parameters for DiscountTypeMaster Table
	@CompanyID TINYINT=NULL
	,@DiscountTypeID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				DiscountTypeID, 
  				DiscountTypeText
  		FROM dbo.DiscountTypeMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	 DiscountTypeID= @DiscountTypeID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

