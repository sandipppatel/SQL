
CREATE PROCEDURE[Usp_SC_Insert_SubscriptionEmployerTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 12/09/2021
-- Description	: when user subscribe any plan then insert the  details of user and plan
-- =============================================
@SubscriptionEmployerTxnID INT=0
,@SubscriptionPlanID INT=0
,@EmployerID INT=0
,@UserID INT=0
,@PaymentModeID INt=0
,@PlanStatusID INT=0
,@Email VARCHAR(255)=NULL
,@FirstName VARCHAR(50)=NULL
,@LastName VARCHAR(50)=NULL
,@PayerID VARCHAR(100)=NULL
,@PaymentReferenceID VARCHAR(50)=NULL
,@PaypalResponse VARCHAR(MAX)=NULL
,@ActualPrice DECIMAL(9,2)=NULL
,@PaidPrice DECIMAL(9,2)=NULL
,@DiscountPercentage DECIMAL(9,2)=NULL
,@PaymentNote VARCHAR(1000)=NULL
,@PaymentAttachmentFilePath VARCHAR(255)=NULL
,@PaymentDate DATETIME=NULL
,@StartDate Datetime=NULL
,@EndDate Datetime=NULL
,@CreatedOrModifiedBy INT =0
,@SubscriptionPaypaResponseID   INT = 0
,@SubscriptionStatusID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 
		
		DECLARE @MaxEmailSubscription INT=0
			,@MaxEmailRegister INT=0
			,@MaxUniqueJob INT=0
			,@UsedAutomaticIndicator INT= 0
			,@UsedEmailRegister INT= 0
			,@SubscriptionEmployerTxnHistoryID INT=0
			,@PaypalSubscriberDetailID INT=0
			,@InvoiceNumber VARCHAR(20) = NULL
					
		SET @InvoiceNumber = (SELECT CONCAT( (SELECT CAST((SELECT YEAR(GETUTCDATE())) AS VARCHAR(4))),(SELECT CAST((SELECT MONTH(GETUTCDATE())) AS VARCHAR(2))),
								(SELECT CAST((SELECT LEFT(CAST(RAND()*1000000000+999999 AS INT),5)) AS VARCHAR(5)))));
		IF(@SubscriptionPlanID>0 AND @EmployerID>0 AND @UserID>0)
			BEGIN
				SELECT @MaxEmailSubscription=MaxEmailSubscription,@MaxEmailRegister=MaxEmailRegister,@MaxUniqueJob=MaxUniqueJob
				FROM SubscriptionPlanTxn WITH(NOLOCK) WHERE SubscriptionPlanID=@SubscriptionPlanID
				
				--BEGIN TRANSACTION; 
					INSERT INTO SubscriptionEmployerTxn(
						SubscriptionPlanID
						,EmployerID
						,MaxEmailSubscription
						,MaxEmailRegister
						,UsedAutomaticIndicator
						,UsedEmailRegister
						,CreatedBy
						,CreatedDate					
						)
					VALUES(
						@SubscriptionPlanID
						,@EmployerID
						,@MaxEmailSubscription
						,@MaxEmailRegister
						,@UsedAutomaticIndicator
						,@UsedEmailRegister
						,@CreatedOrModifiedBy
						,GETUTCDATE()
					)
					SET @SubscriptionEmployerTxnID = IDENT_CURRENT('SubscriptionEmployerTxn');		

					IF(@SubscriptionEmployerTxnID > 0)
						BEGIN
							IF(@PayerID IS NOT NULL)
								BEGIN
									INSERT INTO PaypalSubscriberDetail(
										Email
										,FirstName
										,LastName
										,PayerID
										)
									VALUES(
										@Email
										,@FirstName
										,@LastName
										,@PayerID
										)

									SET @PaypalSubscriberDetailID=IDENT_CURRENT('PaypalSubscriberDetail');		
								END;  
							INSERT INTO SubscriptionEmployerTxnHistory(
								SubscriptionEmployerTxnID
								,InvoiceNumber
								,MaxUniqueJob
								,UsedUniquejob
								,PaymentModeID
								,PlanStatusID
								,SubscriptionStatusID
								,UserID
								,StartDate
								,EndDate
								,CreatedBy
								,CreatedDate
								)
							VALUES(
								@SubscriptionEmployerTxnID
								,@InvoiceNumber
								,@MaxUniqueJob
								,0
								,@PaymentModeID
								,@PlanStatusID
								,@SubscriptionStatusID
								,@UserID
								,@StartDate
								,@EndDate
								,@CreatedOrModifiedBy
								,GETUTCDATE()
							)
							SET @SubscriptionEmployerTxnHistoryID=IDENT_CURRENT('SubscriptionEmployerTxnHistory');	

							IF(@SubscriptionEmployerTxnHistoryID > 0 AND @PaypalSubscriberDetailID > 0)
								BEGIN
									INSERT INTO [dbo].[SubscriptionEmployerTxnReference]
								         ([SubscriptionEmployerTxnHistoryID]
								         ,[PaymentReferenceID]
										 ,[SubscriptionPlanID]
								         ,[PaypalResponse]
								         ,[PaypalSubscriberDetailID]
								         ,[SubscriptionPaypalResponseID]
										 ,[PaidPrice])
									VALUES
								         (@SubscriptionEmployerTxnHistoryID
								         ,@PaymentReferenceID
										 ,@SubscriptionPlanID
								         ,@PaypalResponse
								         ,@PaypalSubscriberDetailID
								         ,@SubscriptionPaypaResponseID
										 ,@PaidPrice)
									
								END
						END
				--COMMIT TRANSACTION;
			END
	SELECT @SubscriptionEmployerTxnID;
	END TRY
	BEGIN CATCH
		--IF @@TRANCOUNT > 0
  --          ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

