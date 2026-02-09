
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 10-01-2022
-- Description:	Carry Forward Unused Subscription Data
-- =============================================
CREATE PROCEDURE [Usp_SC_CarryForwardSubscriptionData]
@CurrentSubscriptionEmployerTxnHistoryID AS INT = 0,
@PreviousSubscriptionEmployerTxnHistoryID AS INT = 0,
@UserID AS INT = 0 
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
			DECLARE @CarryForwardUniqueJob AS INT = 0;
			DECLARE @IntervalUnit AS NVARCHAR(50);
			DECLARE @EndDate AS DATETIME;
			DECLARE @RemainingMonth AS INT;
			
			SET @IntervalUnit = (SELECT TOP 1 SBC.IntervalUnit FROM SubscriptionEmployerTxnHistory SETH WITH(NOLOCK)
				INNER JOIN SubscriptionEmployerTxn SETxn WITH(NOLOCK) ON SETH.SubscriptionEmployerTxnID = SETxn.SubscriptionEmployerTxnID 
				INNER JOIN  SubscriptionBillingCycle SBC WITH(NOLOCK) ON SETxn.SubscriptionPlanID = SBC.SubscriptionPlanID
				WHERE SubscriptionEmployerTxnHistoryID = @PreviousSubscriptionEmployerTxnHistoryID) 

			IF(@IntervalUnit = 'Year')
			BEGIN 				 
				SET @EndDate = (SELECT TOP 1 EndDate FROM SubscriptionEmployerTxnHistory WITH(NOLOCK) WHERE SubscriptionEmployerTxnHistoryID = @PreviousSubscriptionEmployerTxnHistoryID)
				 
				SET @RemainingMonth = (DATEDIFF(month, GETUTCDATE(), @EndDate) - 1);
							
				SET @CarryForwardUniqueJob = ISNULL((SELECT TOP 1 ((MaxUniqueJob + CarryForwardUniqueJob) - UsedUniquejob) FROM SubscriptionEmployerTxnHistory WITH(NOLOCK) 
				WHERE SubscriptionEmployerTxnHistoryID = @PreviousSubscriptionEmployerTxnHistoryID), 0);
				
				IF(@RemainingMonth > 0)
				BEGIN
					SET @CarryForwardUniqueJob = @CarryForwardUniqueJob + ISNULL((SELECT TOP 1 (MaxUniqueJob * @RemainingMonth) FROM SubscriptionEmployerTxnHistory  WITH(NOLOCK)
					WHERE SubscriptionEmployerTxnHistoryID = @PreviousSubscriptionEmployerTxnHistoryID), 0);
				END; 
			END;
			ELSE
			BEGIN 
				SET @CarryForwardUniqueJob = ISNULL((SELECT TOP 1 ((MaxUniqueJob + CarryForwardUniqueJob) - UsedUniquejob) FROM SubscriptionEmployerTxnHistory  WITH(NOLOCK)
				WHERE SubscriptionEmployerTxnHistoryID = @PreviousSubscriptionEmployerTxnHistoryID), 0);
			END; 
			 
			--UPDATE SubscriptionEmployerTxnHistory SET MaxUniqueJob = 0
			--,ModifiedBy = @UserID
			--,ModifiedDate = GETUTCDATE()
			--WHERE SubscriptionEmployerTxnHistoryID = @PreviousSubscriptionEmployerTxnHistoryID
			
			UPDATE SubscriptionEmployerTxnHistory SET CarryForwardUniqueJob = @CarryForwardUniqueJob
			,ModifiedBy = @UserID
			,ModifiedDate = GETUTCDATE()
			WHERE SubscriptionEmployerTxnHistoryID = @CurrentSubscriptionEmployerTxnHistoryID
		COMMIT TRANSACTION;
	SELECT 1;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

