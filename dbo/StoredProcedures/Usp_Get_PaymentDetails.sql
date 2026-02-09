

CREATE PROCEDURE [Usp_Get_PaymentDetails]
	-- =============================================
	-- Author: Shailesh Desai
	-- Create date	: 06-03-2017
	-- Description	: get all Client Wise Payment Details.....
	--Parameters	: Exec [Usp_Get_PaymentDetails] 35
	-- =============================================
	@CustomerPaymentMasterID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;		
		
		Select CM.ClientName,
				CPM.PaymentAmount, 
				CPM.Reference,
				CPM.PaymentDate,
				TTM.TransactionTypeID,
				CPD.InvoiceDate,
				CPD.InvoiceMasterID,
				CPD.InvoiceNo,
				CPD.InvOriginalAmount,
				--Comment By Shailesh Desai for remove discount field from customer payment tab
				--CPD.InvDiscountDate,
				CPD.InvAmountDue,
				--Comment By Shailesh Desai for remove discount field from customer payment tab
				CPD.InvCreditUsedAmount AS InvDiscountAmount,
				CPD.InvPaymentAmount,
				CPM.AmountDue,
				CPM.AppliedAmount,
				ISNULL(CPM.AmountDue,0) - (ISNULL(CPM.AppliedAmount,0) + ISNULL(Sum(CPD.InvCreditUsedAmount) OVER(),0)) AS BalanceDue,
				--Comment By Shailesh Desai for remove discount field from customer payment tab
				Sum(CPD.InvCreditUsedAmount) OVER() AS DiscountAndCreditAppliedAmount,
				CPM.CustomerBalance,
				CPM.AvailableCredit,
				CPM.Memo,
				Sum(CPD.InvOriginalAmount) OVER() AS TotalOriginalAmt,
				Sum(CPD.InvAmountDue) OVER()  AS TotalAmountDue,
				--Comment By Shailesh Desai for remove discount field from customer payment tab
				Sum(CPD.InvCreditUsedAmount) OVER()  AS TotalDiscountAmt,
				Sum(CPD.InvPaymentAmount) OVER()  AS TotalPayment,
				COUNT(1)OVER() AS TotalCount
		From	CustomerPaymentMaster CPM WITH(NOLOCK) 
				INNER JOIN CustomerPaymentDetail CPD WITH(NOLOCK) ON CPD.CustomerPaymentMasterID = CPM.CustomerPaymentMasterID
				INNER JOIN TransactionTypeMaster TTM WITH(NOLOCK) ON TTM.TransactionTypeID = CPM.TransactionTypeID
				INNER JOIN FinanceClientMaster CM WITH (NOLOCK) ON CPM.ClientID= CM.FinanceClientID
		Where	CPM.CustomerPaymentMasterID = @CustomerPaymentMasterID

		Group By CM.ClientName,
				CPM.PaymentAmount, 
				CPM.Reference,
				CPM.PaymentDate,
				TTM.TransactionTypeID,
				CPD.InvoiceDate,
				CPD.InvoiceMasterID,
				CPD.InvoiceNo,
				CPD.InvOriginalAmount,
				--Comment By Shailesh Desai for remove discount field from customer payment tab
				CPD.InvCreditUsedAmount,
				CPD.InvAmountDue,
				--Comment By Shailesh Desai for remove discount field from customer payment tab
				--CPD.InvDiscountAmount,
				CPD.InvPaymentAmount,
				CPM.AmountDue,
				CPM.AppliedAmount,
				--Comment By Shailesh Desai for remove discount field from customer payment tab
				CPM.CreditAppliedAmount,
				CPM.CustomerBalance,
				CPM.AvailableCredit,
				CPM.Memo
	 
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

