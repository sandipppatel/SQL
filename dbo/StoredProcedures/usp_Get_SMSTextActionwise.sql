

CREATE PROCEDURE [usp_Get_SMSTextActionwise]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 29-12-2017
-- Description	: Get SMS Text Actionwise.
-- Parameters	: Exec [usp_Get_SMSTextActionwise] 1
-- =============================================

--Declare 
	@ActionId INT = 0	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		Select ActionDescription from ActionMaster 
		Where ActionID = @ActionId
     
	 SET NOCOUNT OFF;
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

