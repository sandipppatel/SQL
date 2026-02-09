
CREATE PROCEDURE [Usp_SC_GetAll_GeneratedPDFInvoiceList]  
-- =============================================  
-- Author  : Shailesh Desai  
-- Create date : 13-FEB-2025
-- Description : get specified Invoice summary.....  
-- Parameters : Exec [Usp_SC_GetAll_GeneratedPDFInvoiceList]  0,2500,39,7  
-- =============================================  
@PageNo        INT = 1,  
@PageSize      INT = 0,  
@ClientID      INT = 0,
@CompanyID      INT = 0
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
  
    SELECT InvoicePDFID  
     ,ClientID  
     ,InvoiceNo  
     ,InvoiceDate AS Date  
     ,InvoiceAmount AS Amount  
     ,CreatedBy  
     ,CreatedDate  
     ,COUNT(1) OVER() AS TotalCount  
    FROM InvoicePDFGenerate WITH(NOLOCK)  
    WHERE ClientID = @ClientID 
	AND CompanyID = @CompanyID
    ORDER BY CreatedDate DESC  
  
               
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO

