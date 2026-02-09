CREATE PROCEDURE [Beta_usp_IU_CareerBuilderAPICallTXN]
-- =============================================
--		Author : Shailesh Desai
-- Create date : 06-March-2023
-- Description : Insert/update Career Builder API Call TXN
-- =============================================
	-- Add the parameters for the stored procedure here		
	@CareerBuilderAccountID INT = 0		
	,@ResponceCode VARCHAR(250) = NULL	
	,@CreatedOrModifiedBy INT = 0
	,@IsClickUsed BIT = 0
	
	AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;						
				INSERT INTO [DBO].[CareerBuilderAPICallTXN] (CareerBuilderAccountID,RequestDate,ResponceCode,UserID,IsClickUsed)
				VALUES (@CareerBuilderAccountID,GETDATE(),@ResponceCode,@CreatedOrModifiedBy,@IsClickUsed)			
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

