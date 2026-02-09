
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 10-01-2022
-- Description:	Get Subscription Revise Data
-- EXEC Usp_SC_Get_SubscriptionReviseTxn 2
-- =============================================
CREATE PROCEDURE [Usp_SC_Get_SubscriptionReviseTxn]
@SubscriptionReviseTxnID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT [SubscriptionReviseTxnID]
		      ,[SubscriptionStatusID]
			  ,[SubscriptionEmployerTxnID]
		      ,[PreviousSubscriptionEmployerTxnHistoryID]
			  ,[PreviousPayPalPlanID]
			  ,[PreviousSubscriptionEmployerID]
		      ,[NewSubscriptionEmployerTxnHistoryID]
		      ,[SubscriptionId]
			  ,[NewSubscriptionPlanID]
		      ,[BaToken]
		      ,[Token]		      
			  ,[CreatedBy] AS UserId
		  FROM [dbo].[SubscriptionReviseTxn] WITH(NOLOCK)
		  WHERE SubscriptionReviseTxnID = @SubscriptionReviseTxnID
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

