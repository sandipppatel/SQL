CREATE PROCEDURE [usp_Get_FinanceClientDetail]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 26-06-2018
-- Description	: Get WeekEnd based on Client. 
-- Parameters	: Exec [usp_Get_FinanceClientDetail] 23
-- =============================================

--Declare 
	@ClientID INT = 0	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		Select ClientPortalID 
		From FinanceClientMaster
		Where FinanceClientID = @ClientID

	SET NOCOUNT OFF;

	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

