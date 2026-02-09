  
  
CREATE PROCEDURE [Usp_SC_GetAll_ClientwiseAllCreditPayment]  
-- =============================================  
-- Author: Shailesh Desai  
-- Create date : 12-FEB-2025 
-- Description : get all Client Wise Credit Payment Summary.....  
--Parameters : Exec [Usp_SC_GetAll_ClientwiseAllCreditPayment]  
-- =============================================  
@ClientID INT = 0,
@CompanyID INT = 0
  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
  
             SELECT CPM.CustomerPaymentMasterID,  
                    CPM.Reference,  
                    CPM.PaymentDate,  
					CPM.AvailableCredit,  
                    COUNT(1) OVER() AS TotalCount  
             FROM CustomerPaymentMaster CPM WITH (NOLOCK)  
             WHERE CPM.ClientID = @ClientID 
			 AND   CPM.CompanyID = @CompanyID
    AND CPM.AvailableCredit > 0  
    AND CPM.AvailableCredit IS NOT NULL  
  
    SET NOCOUNT OFF;  
  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO

