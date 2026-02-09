  
CREATE PROCEDURE [Usp_SC_GetAll_ClientwisePaymentSummary]  
-- =============================================  
-- Author: Shailesh Desai  
-- Create date : 12-FEB-2025  
-- Description : get Client Wise Payment List.....  
--Parameters : Exec [Usp_SC_GetAll_ClientwisePaymentSummary]  
-- =============================================  
@PageNo   INT = 1,  
@PageSize INT = 0,
@CompanyID INT = 0 
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
             SELECT CM.FinanceClientID AS ClientID,  
                    CM.ClientName,  
                    Email  =  
         (  
         SELECT TOP 1 Email  
         FROM ClientMaster CM1 WITH (NOLOCK)  
          INNER JOIN FinanceSourceProsClientMapping Map WITH (NOLOCK) ON Map.ClientID = CM1.ClientID  
         WHERE Map.FinanceClientID = CM.FinanceClientID  
         ),        
     PaymentAmount = (Select ISNULL(SUM(CPM1.PaymentAmount), 0) from CustomerPaymentMaster CPM1 WITH (NOLOCK) WHERE CPM1.ClientID = CM.FinanceClientID),                      
                    COUNT(1) OVER() AS TotalCount  
             FROM FinanceClientMaster CM WITH (NOLOCK)  
                  LEFT OUTER JOIN CustomerPaymentMaster CPM WITH (NOLOCK) ON CPM.ClientID = CM.FinanceClientID  
                  LEFT OUTER JOIN CustomerPaymentDetail CPD WITH (NOLOCK) ON CPD.CustomerPaymentMasterID = CPM.CustomerPaymentMasterID  
             WHERE CM.IsActive = 1  AND CPM.CompanyID = @CompanyID
             GROUP BY CM.FinanceClientID,  
                      CM.ClientName;  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO

