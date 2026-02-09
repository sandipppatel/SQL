
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 10-01-2022
-- Description:	IU Subscription Revise Data
-- =============================================
CREATE PROCEDURE[Usp_SC_IU_SubscriptionReviseTxn]
@SubscriptionReviseTxnID AS INT = NULL,
@SubscriptionStatusID AS int= NULL,
@SubscriptionEmployerTxnID AS INT = 0,
@PreviousSubscriptionEmployerTxnHistoryID AS int= NULL,
@PreviousPayPalPlanID AS VARCHAR(150) = NULL,
@PreviousSubscriptionEmployerID AS INT = 0,
@NewSubscriptionEmployerTxnHistoryID AS int= NULL,
@SubscriptionId AS varchar(200)= NULL,
@BaToken AS varchar(1000)= NULL,
@Token AS varchar(1000)= NULL,
@UserId AS  int = NULL,
@NewSubscriptionPlanID AS INT = 0
AS
BEGIN
	BEGIN TRY	 
	IF NOT EXISTS (SELECT TOP 1 * FROM SubscriptionReviseTxn WITH(NOLOCK) WHERE BaToken = @BaToken 	AND SubscriptionId = @SubscriptionId)
		BEGIN
			BEGIN TRANSACTION;
				INSERT INTO [dbo].[SubscriptionReviseTxn]
				   ([SubscriptionStatusID]
				   ,[SubscriptionEmployerTxnID]
				   ,[PreviousSubscriptionEmployerTxnHistoryID]	
				   ,[PreviousPayPalPlanID]	
				   ,[PreviousSubscriptionEmployerID]		   
				   ,[SubscriptionId]
				   ,[NewSubscriptionPlanID]
				   ,[BaToken]
				   ,[CreatedDate]
				   ,[CreatedBy])
				VALUES
				   (@SubscriptionStatusID
				   ,@SubscriptionEmployerTxnID
				   ,@PreviousSubscriptionEmployerTxnHistoryID
				   ,@PreviousPayPalPlanID
				   ,@PreviousSubscriptionEmployerID
				   ,@SubscriptionId
				   ,@NewSubscriptionPlanID
				   ,@BaToken 
				   ,GETUTCDATE()
				   ,@UserId)
			COMMIT TRANSACTION;
			SET @SubscriptionReviseTxnID = IDENT_CURRENT('SubscriptionReviseTxn');
		END;
	ELSE
		BEGIN
			UPDATE [dbo].[SubscriptionReviseTxn]
				SET [NewSubscriptionEmployerTxnHistoryID] = @NewSubscriptionEmployerTxnHistoryID
				   ,[Token] = @Token
				   ,[UpdatedDate] = GETUTCDATE()
				   ,[UpdatedBy] = @UserId
			WHERE BaToken = @BaToken AND SubscriptionId = @SubscriptionId

			SET @SubscriptionReviseTxnID =  (SELECT TOP 1 SubscriptionReviseTxnID FROM SubscriptionReviseTxn WITH(NOLOCK) WHERE BaToken = @BaToken AND SubscriptionId = @SubscriptionId);
		END;
	SELECT @SubscriptionReviseTxnID;
	END TRY
	BEGIN CATCH
		IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
		EXEC uspErrorHandling;
	END CATCH;
END

GO

