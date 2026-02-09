



CREATE PROCEDURE [usp_GetAll_InvoiceTermMaster]
-- =============================================
-- Author		: SHAILESH DESAI
-- Create date	: 05-OCT-2018
-- Description	: Get All InvoiceTermMaster List
-- =============================================
 

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	SELECT InvoiceTermID
			,TermTypeText 
	FROM InvoiceTermMaster	
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

