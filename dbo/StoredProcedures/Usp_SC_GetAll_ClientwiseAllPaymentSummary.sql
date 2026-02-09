  
CREATE PROCEDURE [Usp_SC_GetAll_ClientwiseAllPaymentSummary]  
-- =============================================  
-- Author: Shailesh Desai  
-- Create date : 12-FEB-2025  
-- Description : get all Client Wise Payment Summary.....  
--Parameters : Exec [Usp_SC_GetAll_ClientwiseAllPaymentSummary]  
-- =============================================  
@PageNo   INT = 1,  
@PageSize INT = 0,  
@ClientID INT = 0,
@CompanyID INT = 0
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
             SELECT CPM.CustomerPaymentMasterID,  
                    CPM.Reference,  
                    CPM.PaymentDate,  
                    TTM.TransactionTypeText AS PaymentMethod,  
                    CPM.PaymentAmount AS Amount,  
					CPM.AvailableCredit AS UnPayAmount,  
					Map.ClientName,  
                    ISNULL(Map.Address1, '')+' '+RTRIM(ISNULL(Map.CityName, ''))+' '+RTRIM(ISNULL(Map.StateShortName, ''))+' '+RTRIM(ISNULL(Map.ZIPCode, '')) AS ClientAddress,  
                    Map.Email,  
                    COUNT(1) OVER() AS TotalCount  
             FROM CustomerPaymentMaster CPM WITH (NOLOCK)  
                  INNER JOIN TransactionTypeMaster TTM WITH (NOLOCK) ON TTM.TransactionTypeID = CPM.TransactionTypeID  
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
             ) AS Map ON Map.FinanceClientID = CPM.ClientID  
                         AND DensNo = 1  
             WHERE Map.FinanceClientID = @ClientID
			 AND CPM.CompanyID = @CompanyID;  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO

