
CREATE PROCEDURE[Usp_SC_Insert_SubscriptionContactSale]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 12/10/2021
-- Description	: when user contact for enterprise than insert into SubscriptionContactSale
-- EXEC Usp_SC_Insert_SubscriptionContactSale 1, 'Test Comment'
-- =============================================
@UserId AS INT = 0,
@Comments AS VARCHAR(2000) = '', 
@ContactUsCategoryID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	DECLARE @SubscriptionContactSaleID AS INT = 0;
		INSERT INTO [dbo].[SubscriptionContactSale]
		       ([UserId]
			   ,[ContactUsCategoryID]
		       ,[Comments]
		       ,[CreatedDate]
		       ,[CreatedBy])
		 VALUES
		       (@UserId
			   ,@ContactUsCategoryID
		       ,@Comments
		       ,GETUTCDATE()
		       ,@UserId)		
		SET @SubscriptionContactSaleID = IDENT_CURRENT('SubscriptionContactSale');					
		SELECT @SubscriptionContactSaleID AS SubscriptionContactSaleID;
	END TRY
 	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

