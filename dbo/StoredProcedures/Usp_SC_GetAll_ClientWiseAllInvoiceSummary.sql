  
CREATE PROCEDURE [Usp_SC_GetAll_ClientWiseAllInvoiceSummary]  
-- =============================================  
-- Author  : Shailesh Desai  
-- Create date : 12-FEB-2025  
-- Description : get specified Client Wise total Invoice summary.....  
-- Parameters : Exec [Usp_SC_GetAll_ClientWiseAllInvoiceSummary]  0,2500,39,7  
-- =============================================  
@PageNo        INT = 1,  
@PageSize      INT = 0,  
@ClientID      INT = 0,  
@AgingFilterID INT = 0 ,
@CompanyID     INT = 0 
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
             ;WITH CTE  
                  AS (SELECT InvoiceMasterID,  
                             InvoiceNo,  
                             InvoiceDate AS Date,  
                             DueDate,  
                             DATEDIFF(DAY, InvoiceDate, GETDATE()) AS Aging,  
                             CASE  
                                 WHEN(DATEDIFF(DAY, DATEADD(dd, ISNULL(Terms, 0), InvoiceDate), GETDATE())) > 0  
                                 THEN(DATEDIFF(DAY, DATEADD(dd, ISNULL(Terms, 0), InvoiceDate), GETDATE()))  
                                 ELSE 0  
                             END AS DaysOverDue,  
                             --0 as Aging,  
                             Amount,  
        ConsultantName = (SELECT TOP 1 REPLACE(ISNULL(CMM.FirstName,''),' ','') +' '+ RTRIM(ISNULL(CMM.LastName,'')) 
		FROM vw_InvoiceDetail IND  
     Left JOIN AdjustmentMaster AM WITH(NOLOCK) ON AM.InvoiceDetailID = IND.InvoiceDetailID  
     Left JOIN EmploymentMaster EMM WITH(NOLOCK) ON EMM.EmploymentMasterID = AM.EmploymentMasterID  
     Left JOIN CandidateMaster CMM WITH(NOLOCK) ON CMM.CandidateID=EMM.CandidateID  
     WHERE IND.InvoiceMasterID = CID.InvoiceMasterID),  
                             OpenBalance = OpenBalance -  
                      (  
                          SELECT TOP 1 ISNULL(PaymetApplied, 0)  
                          FROM InvoiceMaster WITH (NOLOCK)  
                          WHERE InvoiceMasterID = CID.InvoiceMasterID  
                      ),  
                             --CID.OpenBalance,  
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
                      WHERE Map.FinanceClientID = @ClientID)  
                  SELECT InvoiceMasterID,  
                         InvoiceNo,  
                         Date,  
                         DueDate,  
                         Aging,  
                         DaysOverDue,  
                         --0 as Aging,  
                         Amount,  
						 ConsultantName,  
                         OpenBalance,  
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
                  FROM CTE  
                  WHERE(((@AgingFilterID = 1)  
                         AND Aging < 1)  
                        OR ((@AgingFilterID = 2)  
                            AND Aging <= 7)-- DATEDIFF(DAY,InvoiceDate,GETDATE()) <= 7 )  
                        OR ((@AgingFilterID = 3)  
                            AND Aging <= 15)  
                        OR ((@AgingFilterID = 4)  
                            AND Aging <= 30|31) -- DATEDIFF(DAY, GETDATE(), DATEADD(MONTH, 1, GETDATE())) )  
                        OR ((@AgingFilterID = 5)  
                            AND Aging <= 45)  
                        OR ((@AgingFilterID = 6)  
                            AND Aging <= 60)  
                        OR ((@AgingFilterID = 7)  
                            AND Aging <= 75)  
                        OR ((@AgingFilterID = 8)  
                            AND Aging <= 90)  
                        OR ((@AgingFilterID = 9)  
                            AND Aging <= 120)  
                        OR ((@AgingFilterID = 10)  
                            AND Aging > 120)  
                        OR ((@AgingFilterID = 0)  
                            AND 1 = 1))  
                       AND ClientID = @ClientID
					   AND CompanyID = @CompanyID  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO

