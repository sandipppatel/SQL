


CREATE VIEW [dbo].[vw_InvoiceDetail]
AS
SELECT        dbo.InvoiceMaster.InvoiceMasterID, dbo.InvoiceMaster.InvoiceNo, dbo.InvoiceMaster.InvoiceDate, dbo.InvoiceMaster.PONo, dbo.InvoiceMaster.ClientID, 
                         dbo.InvoiceMaster.AddressID, dbo.InvoiceMaster.CustomerMessage,dbo.InvoiceMaster.Memo, 
                         dbo.InvoiceMaster.TotalNetAmount, dbo.InvoiceMaster.PaymetApplied,dbo.InvoiceMaster.DiscountAmt, dbo.InvoiceMaster.BalanceDue, dbo.InvoiceDetail.ServicedDate, 
                         dbo.InvoiceDetail.Quantity, dbo.InvoiceDetail.ItemDescription, dbo.InvoiceDetail.RatePerUnit, dbo.InvoiceDetail.Amount, 
                         dbo.InvoiceDetail.QBTimesheetWorkedHoursID, Map.ClientName, Map.Address1, Map.Address2, 
                         Map.ZIPCode, Map.CityName, Map.StateShortName, ISNULL(dbo.InvoiceMaster.Terms,0) AS Terms, dbo.InvoiceDetail.InvoiceDetailID
						 ,AM.EmploymentMasterID,dbo.InvoiceMaster.DiscountPercentage,dbo.InvoiceMaster.DiscountType
FROM            dbo.InvoiceMaster   WITH(NOLOCK) INNER JOIN
                         dbo.InvoiceDetail   WITH(NOLOCK) ON dbo.InvoiceMaster.InvoiceMasterID = dbo.InvoiceDetail.InvoiceMasterID Left JOIN
						 dbo.QBTimesheetWorkedHours QBTW WITH(NOLOCK) ON QBTW.QBTimesheetWorkedHoursID = dbo.InvoiceDetail.QBTimesheetWorkedHoursID 	Left Join
						dbo.QBTimesheet QB WITH(NOLOCK) ON QB.QBTimesheetID = QBTW.QBTimesheetID Inner Join
						   (
							  SELECT Map1.FinanceClientID,
								    FCM.ClientName,
								    CM.Mobile,
								    CM.Fax,
								    CM.Email,
								    AM.Address1,
								    AM.Address2,
								    CTM.CityName,
								    SM.StateShortName,
								    ZM.ZIPCode,
								    ROW_NUMBER() OVER(PARTITION BY Map1.FinanceClientID ORDER BY Map1.FinanceClientID) DensNo
							  FROM FinanceSourceProsClientMapping Map1 WITH (NOLOCK)
								  LEFT JOIN FinanceClientMaster FCM WITH (NOLOCK) ON FCM.FinanceClientID = Map1.FinanceClientID
								  LEFT JOIN ClientMaster CM WITH (NOLOCK) ON Map1.CLIENTID = CM.ClientID
								  LEFT JOIN ClientAddressTxn CAT WITH (NOLOCK) ON CAT.CLIENTID = CM.ClientID
								  LEFT JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = CAT.AddressID
								  LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = AM.ZIPCodeID
								  LEFT JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID
								  LEFT JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CTM.StateID
						   ) AS Map ON Map.FinanceClientID = dbo.InvoiceMaster.ClientID
									AND DensNo = 1
						 Left Join AdjustmentMaster AM ON AM.InvoiceDetailID = dbo.InvoiceDetail.InvoiceDetailID

GO

