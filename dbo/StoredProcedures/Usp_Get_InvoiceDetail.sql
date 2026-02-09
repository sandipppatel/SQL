CREATE PROCEDURE [Usp_Get_InvoiceDetail]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 03-01-2016
	-- Description	: get specified Invoice Detail.....
	-- Parameters	: Exec [Usp_Get_InvoiceDetail] 11
	-- Updated By   : Shailesh Desai For Set PaymentApplied And DiscountAmt For Invoice Detail
	-- =============================================

	@InvoiceMasterID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT  InvoiceMasterID,
				IND.InvoiceDetailID,
				InvoiceNo as InvoiceCode,
				InvoiceDate,
				PONo as PoNo,
				IND.ClientID,
				AddressID,
				CustomerMessage,
				--IsOnlinePayment,
				Memo,
				TotalNetAmount as TotalAmount,
				PaymetApplied = (SELECT (SUM(InvPaymentAmount) + SUM(InvCreditUsedAmount))
								FROM CustomerPaymentDetail CPD WITH (NOLOCK)
								WHERE CPD.InvoiceMasterID = @InvoiceMasterID),
				IsNULL(DiscountAmt,0) AS DiscountAmt,
				IsNULL(DiscountAmt,0) AS TotalDiscountAmt,
				BalanceDue,
				IsPreApplied = (Select TOP 1 IsPreApplied from ClientInvoiceConfigMaster WITH(NOLOCK) WHERE ClientID IN (Select TOP 1 ClientId From InvoiceMaster WHERE InvoiceMasterID = @InvoiceMasterID)),
				--Comment By Shailesh Desai for remove discount field from customer payment tab
				--DiscAmt = (SELECT sum(InvDiscountAmount)
				--				FROM CustomerPaymentDetail CPD WITH (NOLOCK)
				--				WHERE CPD.InvoiceMasterID = @InvoiceMasterID),
				ServicedDate as QBTDated,
				Quantity as QBTHoursWorked,
				ItemDescription as QBTNotes,
				RatePerUnit as PayRate,
				Amount,
				IND.QBTimesheetWorkedHoursID,
				ClientName,
				Address1,
				Address2,
				ZIPCode,
				CityName,
				StateShortName,
				Terms,
				Terms As Termsindays,
				DATEADD(day,IND.Terms,IND.InvoiceDate) As DueDate,
				IND.EmploymentMasterID,
				QBTP.QBTPayRollTypeID,
				REPLACE(ISNULL(CMM.FirstName,''),' ','') +' '+ RTRIM(ISNULL(CMM.LastName,'')) as EmployeeName,
				QBTP.QBTPayRollTypeText as PayrollType,
				PaymentDate = (select top 1 PaymentDate from CustomerPaymentMaster CPM Inner Join CustomerPaymentDetail CPD ON
								CPM.CustomerPaymentMasterID = CPD.CustomerPaymentMasterID
								WHERE CPD.InvoiceMasterID = @InvoiceMasterID),
				ISNULL(Address1,'') +' '+ RTRIM(ISNULL(CityName,'')) +' '+ RTRIM(ISNULL(StateShortName,'')) +' '+ RTRIM(ISNULL(ZIPCode,'')) as ClientAddress,
				IND.DiscountPercentage,
				IND.DiscountType,
				COUNT(1)OVER() AS TotalCount
			FROM vw_InvoiceDetail IND
				 Left JOIN AdjustmentMaster AM WITH(NOLOCK) ON AM.InvoiceDetailID = IND.InvoiceDetailID
				 Left JOIN EmploymentMaster EMM WITH(NOLOCK) ON EMM.EmploymentMasterID = AM.EmploymentMasterID
				 Left JOIN CandidateMaster CMM WITH(NOLOCK) ON CMM.CandidateID=EMM.CandidateID
				 Left JOIN QBTPayRollTypeMaster QBTP WITH(NOLOCK)  ON QBTP.QBTPayRollTypeID = AM.QBTPayRollTypeID
			WHERE InvoiceMasterID = @InvoiceMasterID


			--Comment By Shailesh Desai for remove discount field from customer payment tab
			--SELECT  dbo.CustomerPaymentMaster.ClientID, dbo.CustomerPaymentMaster.PaymentAmount, dbo.CustomerPaymentMaster.PaymentDate AS PaymentHistoryDate, 
			--		dbo.CustomerPaymentDetail.InvoiceMasterID, dbo.CustomerPaymentDetail.InvDiscountAmount AS PaymentHistoryDiscAmount, dbo.CustomerPaymentDetail.InvOriginalAmount, 
			--		dbo.CustomerPaymentDetail.InvPaymentAmount AS PaymentHistoryAmount   --, ISNULL(dbo.CustomerPaymentDetail.InvPaymentAmount,0) + ISNULL(dbo.CustomerPaymentDetail.InvDiscountAmount,0) PaymentHistoryAmount
			--FROM    dbo.CustomerPaymentDetail WITH(NOLOCK)  INNER JOIN
			--		dbo.CustomerPaymentMaster  WITH(NOLOCK) ON dbo.CustomerPaymentDetail.CustomerPaymentMasterID = dbo.CustomerPaymentMaster.CustomerPaymentMasterID
			--WHERE dbo.CustomerPaymentDetail.InvoiceMasterID = @InvoiceMasterID


			SELECT  dbo.CustomerPaymentMaster.ClientID, dbo.CustomerPaymentMaster.PaymentAmount, dbo.CustomerPaymentMaster.PaymentDate AS PaymentHistoryDate, 
					dbo.CustomerPaymentDetail.InvoiceMasterID, dbo.CustomerPaymentDetail.InvOriginalAmount, 
					dbo.CustomerPaymentDetail.InvPaymentAmount AS PaymentHistoryAmount,
					dbo.CustomerPaymentDetail.InvCreditUsedAmount AS PaymentHistoryUsedCreditAmount
			FROM    dbo.CustomerPaymentDetail WITH(NOLOCK)  INNER JOIN
					dbo.CustomerPaymentMaster  WITH(NOLOCK) ON dbo.CustomerPaymentDetail.CustomerPaymentMasterID = dbo.CustomerPaymentMaster.CustomerPaymentMasterID
			WHERE dbo.CustomerPaymentDetail.InvoiceMasterID = @InvoiceMasterID
			order by PaymentHistoryDate desc


			
	 
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

