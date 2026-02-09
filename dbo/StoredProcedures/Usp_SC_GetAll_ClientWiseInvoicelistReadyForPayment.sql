  
CREATE PROCEDURE [Usp_SC_GetAll_ClientWiseInvoicelistReadyForPayment]  
-- =============================================  
-- Author  : Shailesh Desai  
-- Create date : 12-FEB-2025  
-- Description : get specified Client Wise Invoicelist Ready For Payment.....  
--Parameters : Exec [Usp_SC_GetAll_ClientWiseInvoicelistReadyForPayment]  0,2500,23  
-- =============================================  
@PageNo   INT = 1,  
@PageSize INT = 0,  
@ClientID INT = 0,
@CompanyID INT = 0  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
             SELECT InvoiceMasterID,  
                    InvoiceNo AS InvoiceNumber,  
                    InvoiceDate AS InvDate,  
                    DueDate,  
                    DATEDIFF(DAY, InvoiceDate, GETDATE()) AS Aging,  
                    --0 as Aging,  
                    Amount AS InvOriginalAmt,  
             (  
                 SELECT (SUM(InvPaymentAmount) + SUM(InvCreditUsedAmount))  
                 FROM CustomerPaymentDetail CPD WITH (NOLOCK)  
                 WHERE CPD.InvoiceMasterID = CID.InvoiceMasterID  
             ) AS PaidAmount,  
                    CASE  
                        WHEN  
             (  
                 SELECT (SUM(InvPaymentAmount) + SUM(InvCreditUsedAmount))  
                 FROM CustomerPaymentDetail CPD WITH (NOLOCK)  
                 WHERE CPD.InvoiceMasterID = CID.InvoiceMasterID  
             ) > 0  
                        THEN(CAST(OpenBalance AS DECIMAL(8, 2)) - CAST(  
                                                                      (  
                                                                          SELECT PayAmt = (SUM(InvPaymentAmount) + SUM(InvCreditUsedAmount))  
                                                                          FROM CustomerPaymentDetail CPD WITH (NOLOCK)  
                                                                          WHERE CPD.InvoiceMasterID = CID.InvoiceMasterID  
                                                                      ) AS DECIMAL(8, 2)))  
                        ELSE CAST(OpenBalance AS DECIMAL(8, 2))  
                    END AS InvAmountDue    ,  
                    --,0 AS InvDiscountAmt  
                    0 AS InvPayment    ,  
                    --,sum(Amount) OVER () AS CustomerBalance  
                    SUM(Amount) OVER() AS TotalOriginalAmt,  
                    SUM(CASE  
                            WHEN  
                       (  
                           SELECT (SUM(InvPaymentAmount) + SUM(InvCreditUsedAmount))  
                           FROM CustomerPaymentDetail CPD WITH (NOLOCK)  
                           WHERE CPD.InvoiceMasterID = CID.InvoiceMasterID  
                       ) > 0  
                            THEN(CAST(OpenBalance AS  DECIMAL(8, 2)) - CAST(  
                                                                           (  
                                                                               SELECT PayAmt = (SUM(InvPaymentAmount) + SUM(InvCreditUsedAmount))  
                                                                               FROM CustomerPaymentDetail CPD WITH (NOLOCK)  
                                                                               WHERE CPD.InvoiceMasterID = CID.InvoiceMasterID  
                                                                           ) AS DECIMAL(8, 2)))  
                            ELSE CAST(OpenBalance AS DECIMAL(8, 2))  
                        END) OVER() AS TotalAmountDue,  
                    SUM(CASE  
                            WHEN  
                       (  
                           SELECT (SUM(InvPaymentAmount) + SUM(InvCreditUsedAmount))  
                           FROM CustomerPaymentDetail CPD WITH (NOLOCK)  
                           WHERE CPD.InvoiceMasterID = CID.InvoiceMasterID  
                       ) > 0  
                            THEN(CAST(OpenBalance AS  DECIMAL(8, 2)) - CAST(  
                                                                           (  
                                                 SELECT PayAmt = (SUM(InvPaymentAmount) + SUM(InvCreditUsedAmount))  
                                                                               FROM CustomerPaymentDetail CPD WITH (NOLOCK)  
                                                                               WHERE CPD.InvoiceMasterID = CID.InvoiceMasterID  
                                                                           ) AS DECIMAL(8, 2)))  
                            ELSE CAST(OpenBalance AS DECIMAL(8, 2))  
                        END) OVER() AS CustomerBalance,  
                    0 AS TotalPayment,  
     DiscountAmt AS InvDiscountAmt,  
     --SUM(DiscountAmt) OVER() AS TotalDiscountAmt,   
     AvailableCredit = (Select SUM(AvailableCredit) From CustomerPaymentMaster WHERE ClientID = @ClientID),       
                    --,0 AS TotalDiscountAmt  
                    CID.ClientID,  
                    Map.ClientName,  
                    Map.Mobile,  
                    Map.Fax,  
                    Map.Email,  
                    Map.Address1,  
                    Map.Address2,  
                    Map.CityName,  
                    Map.StateShortName,  
                    Map.ZIPCode,  
                    ISNULL(Map.Address1, '')+' '+RTRIM(ISNULL(Map.CityName, ''))+' '+RTRIM(ISNULL(Map.StateShortName, ''))+' '+RTRIM(ISNULL(Map.ZIPCode, '')) AS ClientAddress,  
                    COUNT(1) OVER() AS TotalCount,
					CID.CompanyID
             INTO #TempInvDtl  
             FROM vw_SC_ClientAllInvoiceDetail CID WITH (NOLOCK)  
                  INNER JOIN  
             (  
                 SELECT Map1.FinanceClientID,  
                        CM.ClientName,  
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
                      LEFT JOIN ClientMaster CM WITH (NOLOCK) ON Map1.CLIENTID = CM.ClientID  
                      LEFT JOIN ClientAddressTxn CAT WITH (NOLOCK) ON CAT.CLIENTID = CM.ClientID  
                      LEFT JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = CAT.AddressID  
                      LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = AM.ZIPCodeID  
                      LEFT JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID  
                      LEFT JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CTM.StateID  
             ) AS Map ON Map.FinanceClientID = CID.ClientID  
                         AND DensNo = 1  
             WHERE CID.ClientID = @ClientID
			 AND CID.CompanyID = @CompanyID;
			 
             SELECT InvoiceMasterID,  
                    InvoiceNumber,  
                    InvDate,  
                    DueDate,  
                    Aging,  
                    InvOriginalAmt,  
                    PaidAmount,  
                    InvAmountDue,  
					InvDiscountAmt,  
                    --,InvDiscountAmt  
                    InvPayment,  
                    CustomerBalance,  
					AvailableCredit,  
                    SUM(InvOriginalAmt) OVER() TotalOriginalAmt,  
                    TotalAmountDue,  
                    TotalPayment,  
                    SUM(InvDiscountAmt) OVER() AS TotalDiscountAmt, --TotalDiscountAmt,  
                    ClientID,  
                    ClientName,  
                    Mobile,  
                    Fax,  
                    Email,  
                    Address1,  
                    Address2,  
                    CityName,  
                    StateShortName,  
                    ZIPCode,  
                    ClientAddress,  
                    TotalCount  
             FROM #TempInvDtl  
             WHERE InvAmountDue > 0;  
  
    SELECT CPM.CustomerPaymentMasterID,  
                    CPM.Reference,  
                    CPM.PaymentDate,  
					CPM.AvailableCredit,  
                    COUNT(1) OVER() AS TotalCount  
             FROM CustomerPaymentMaster CPM WITH (NOLOCK)  
             WHERE CPM.ClientID = @ClientID  
				AND CPM.CompanyID = @CompanyID
				AND CPM.AvailableCredit > 0  
				AND CPM.AvailableCredit IS NOT NULL  
  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO

