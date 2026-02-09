CREATE PROCEDURE [Usp_Get_InvoiceDetailForPDF]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 09-March-2021
	-- Description	: get specified Invoice Detail.....
	-- Parameters	: Exec [Usp_Get_InvoiceDetailForPDF] 11	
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
				ITM.TermTypeText,
				Terms As Termsindays,
				DATEADD(day,IND.Terms,IND.InvoiceDate) As DueDate,
				IND.EmploymentMasterID,
				QBTP.QBTPayRollTypeID,
				REPLACE(ISNULL(CMM.FirstName,''),' ','') +' '+ RTRIM(ISNULL(CMM.LastName,'')) as EmployeeName,
				QBTP.QBTPayRollTypeText as PayrollType,
				PaymentDate = (select top 1 PaymentDate from CustomerPaymentMaster CPM Inner Join CustomerPaymentDetail CPD ON
								CPM.CustomerPaymentMasterID = CPD.CustomerPaymentMasterID
								WHERE CPD.InvoiceMasterID = @InvoiceMasterID),
				RTRIM(ISNULL(CityName,'')) +', '+ RTRIM(ISNULL(StateShortName,'')) +' '+ RTRIM(ISNULL(ZIPCode,'')) as ClientAddress,				
				IND.DiscountPercentage,
				IND.DiscountType,
				IDM.DiscountTypeText,
				HiringManager = (SELECT TOP 1 CHM.ClientHiringManagerName FROM EmploymentMaster EM WITH(NOLOCK)
									Inner Join EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK) ON EOTxn.EmploymentMasterID = EM.EmploymentMasterID
									Inner Join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOTxn.OfferAcceptedTXNID
									Inner join OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
									Inner Join MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
									Inner Join Selection S WITH(NOLOCK) ON S.SelectionID = MS.SelectionID
									Inner Join SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
									Inner Join RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
									Inner Join RequirementHiringManagerTxn RHT WITH(NOLOCK) ON RHT.RequirementID = RM.RequirementID
									INNER JOIN ClientHiringManagerMaster CHM WITH(NOLOCK) ON CHM.ClientHiringManagerID = RHT.ClientHiringManagerID
									LEFT OUTER JOIN (SELECT EmploymentOATXNID , EmploymentExpectedEndDate AS EEDate
														 FROM EmploymentEnd ED WITH(NOLOCK) 
															where ModifiedDate = (Select Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
																						Where ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)
													) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
								Where EM.EmploymentMasterID = EMM.EmploymentMasterID
									AND MS.ActionTaken = 7
									AND SS.ActionID = 7),
				COUNT(1)OVER() AS TotalCount
			FROM vw_InvoiceDetail IND
				 Left JOIN AdjustmentMaster AM WITH(NOLOCK) ON AM.InvoiceDetailID = IND.InvoiceDetailID
				 Left JOIN EmploymentMaster EMM WITH(NOLOCK) ON EMM.EmploymentMasterID = AM.EmploymentMasterID
				 Left JOIN CandidateMaster CMM WITH(NOLOCK) ON CMM.CandidateID=EMM.CandidateID
				 Left JOIN QBTPayRollTypeMaster QBTP WITH(NOLOCK)  ON QBTP.QBTPayRollTypeID = AM.QBTPayRollTypeID
				 LEFT JOIN InvoiceTermMaster ITM  WITH(NOLOCK)  ON ITM.InvoiceTermID = IND.Terms
				 LEFT JOIN InvoiceDiscountMaster IDM WITH(NOLOCK)  ON IDM.InvoiceDiscountID = IND.DiscountType
			WHERE InvoiceMasterID = @InvoiceMasterID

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

