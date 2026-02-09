


CREATE PROCEDURE [Beta_usp_GetAll_TransactionType]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 10-01-2017
-- Description	: Get All TransactionType List
-- =============================================
 

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	SELECT TransactionTypeID,
			TransactionTypeText from TransactionTypeMaster
	ORDER BY TransactionTypeText ASC
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

