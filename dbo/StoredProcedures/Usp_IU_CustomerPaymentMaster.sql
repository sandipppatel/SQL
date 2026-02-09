

CREATE PROCEDURE [Usp_IU_CustomerPaymentMaster]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 10-01-2017
	-- Description	: Insert or update CustomerPaymentMaster and CustomerPaymentDetail 
	-- Parameters	: Exec [Usp_IU_CustomerPaymentMaster]
	-- =============================================
	 @CustomerPaymentMasterID INT = 0
	,@ClientID	INT = 0
	,@PaymentAmount decimal(18,2) = 0 
	,@PaymentDate	Datetime = GetDate
	,@Reference	varchar(150) = NULL
	,@CustomerBalance decimal(18,2) = 0 
	,@Memo	varchar(500) = NULL
	,@AmountDue decimal(18,2) = 0
	,@AppliedAmount decimal(18,2) = 0
	,@CreditAppliedAmount decimal(18,2) = 0
	,@TransactionTypeID	int   = NULL
	,@CreatedAndModifiedBy	int = 0  	
	,@CPDetailType CustomerPaymentDetailType READONLY
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT = 0 

		 IF  @CustomerPaymentMasterID IS NOT NULL OR @CustomerPaymentMasterID > 0 
			BEGIN
 
			IF ( NOT EXISTS ( SELECT 1 FROM CustomerPaymentMaster WITH (NOLOCK)
						WHERE CustomerPaymentMasterID = @CustomerPaymentMasterID
						))
			BEGIN
		 
						INSERT INTO [dbo].[CustomerPaymentMaster]
								   (ClientID,
									PaymentAmount,
									PaymentDate,
									Reference,
									CustomerBalance,
									Memo,
									AmountDue,
									AppliedAmount,
									CreditAppliedAmount,
									TransactionTypeID,
									CreatedBy,
									CreatedDate,
									AvailableCredit
									)
							 VALUES
								   (@ClientID,
									@PaymentAmount,
									@PaymentDate,
									@Reference,
									@CustomerBalance,
									@Memo,
									@AmountDue,
									@AppliedAmount,
									@CreditAppliedAmount,
									@TransactionTypeID,
								   @CreatedAndModifiedBy,
								   GETDATE(),
								   @PaymentAmount - @AppliedAmount)


				SET @ID = IDENT_CURRENT('CustomerPaymentMaster')

			END
			ELSE
			BEGIN
				
				UPDATE [dbo].[CustomerPaymentMaster]
				   SET ClientID = @ClientID,
						PaymentAmount = @PaymentAmount,
						PaymentDate = @PaymentDate,
						Reference = @Reference,
						CustomerBalance = @CustomerBalance,
						Memo = @Memo,
						AmountDue = @AmountDue,
						AppliedAmount = @AppliedAmount,
						CreditAppliedAmount = @CreditAppliedAmount,
						TransactionTypeID = @TransactionTypeID
					  ,[ModifiedBy] = @CreatedAndModifiedBy
					  ,[ModifiedDate] = GETDATE()
					  ,AvailableCredit = @PaymentAmount - @AppliedAmount
				WHERE  CustomerPaymentMasterID = @CustomerPaymentMasterID

				SELECT @ID = @CustomerPaymentMasterID

			END
 
			IF(@ID <> 0)
				BEGIN
					-- tbale InvoiceDetail
					IF NOT EXISTS (SELECT 1 FROM CustomerPaymentDetail where CustomerPaymentMasterID = @ID)
						BEGIN

						DECLARE @min INT = 1,@max INT = (Select Count(1) From @CPDetailType),@CPDID INT = 0;
						
						IF OBJECT_ID('tempdb..#CreditCustomerPaymentMaster')IS NOT NULL
						  BEGIN
							 DROP TABLE #CreditCustomerPaymentMaster
						  END
						CREATE TABLE #CreditCustomerPaymentMaster
						  (CPDID INT, CreditCustomerPaymentMasterID INT , UsedCreditAmt NUMERIC(18,2))

						WHILE @min <= @max
							BEGIN
							INSERT INTO DBO.CustomerPaymentDetail
								(CustomerPaymentMasterID,
									InvoiceMasterID,
									InvoiceDate,
									InvoiceNo,
									InvOriginalAmount,									
									InvAmountDue,
									InvCreditUsedAmount,
									InvPaymentAmount)
							SELECT @ID, [InvoiceMasterID]
								  ,[InvoiceDate]
								  ,[InvoiceNo]
								  ,[InvOriginalAmount]								  
								  ,[InvAmountDue] 
								  ,[InvCreditUsedAmount]
								  ,[InvPaymentAmount]
								FROM @CPDetailType
								WHERE SrNo = @min;
								
								SET @CPDID = IDENT_CURRENT('CustomerPaymentDetail')

								IF(@CPDID <> 0 AND EXISTS(Select 1 FROM @CPDetailType ct WHERE SrNo = @min AND ct.CreditCustomerPaymentMasterID IS NOT NULL))
									BEGIN
									
									INSERT  INTO #CreditCustomerPaymentMaster
									 (CPDID , CreditCustomerPaymentMasterID  , UsedCreditAmt )
									Select @CPDID CPDID 
											,CAST(X.[Data] AS INT) AS CreditCustomerPaymentMasterID
											,CAST(Y.[Data] AS NUMERIC(18,2)) AS UsedCreditAmt
										FROM @CPDetailType cd 
										CROSS APPLY dbo.Split(cd.CreditCustomerPaymentMasterID,',') X
										CROSS APPLY dbo.Split(cd.[UsedCreditAmt],',') Y
										WHERE SrNo = @min
										AND X.Id = Y.Id


										INSERT INTO DBO.CustomerCreditPaymentInvoice
										(
											CustomerPaymentDetailID,
											CreditCustomerPaymentMasterID,
											UsedCreditAmt,
											CompanyID
										)
										Select CPDID, CreditCustomerPaymentMasterID, UsedCreditAmt , 1
										FROM #CreditCustomerPaymentMaster

										UPDATE CustomerPaymentMaster
										SET AvailableCredit =  AvailableCredit - UsedCreditAmt  
										from #CreditCustomerPaymentMaster
										where CustomerPaymentMaster.CustomerPaymentMasterID = CreditCustomerPaymentMasterID

										TRUNCATE TABLE #CreditCustomerPaymentMaster

									END
							SET @min = @min + 1;
						END
						

						UPDATE InvoiceMaster SET PaymetApplied = ISNULL(PaymetApplied,0) +  ISNULL([InvPaymentAmount],0)  + ISNULL([InvCreditUsedAmount],0),
								BalanceDue = TotalNetAmount - (ISNULL([InvPaymentAmount],0)  + ISNULL([InvCreditUsedAmount],0) + ISNULL(DiscountAmt,0) + ISNULL(PaymetApplied,0))						 
						FROM @CPDetailType CPD Where InvoiceMaster.InvoiceMasterID = CPD.[InvoiceMasterID]
												 								 
						END					  
				END			
			END	
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

