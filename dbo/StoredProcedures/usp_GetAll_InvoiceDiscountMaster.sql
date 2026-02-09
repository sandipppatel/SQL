



CREATE PROCEDURE [usp_GetAll_InvoiceDiscountMaster]
-- =============================================
-- Author		: SHAILESH DESAI
-- Create date	: 05-OCT-2018
-- Description	: Get All InvoiceDiscountMaster List
-- =============================================
 

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	SELECT InvoiceDiscountID
			,DiscountTypeText
	FROM InvoiceDiscountMaster	
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

