  
CREATE PROCEDURE [Usp_SC_GetAll_ClientInvoiceSummary]  
 -- =============================================  
 -- Author: Shailesh Desai  
 -- Create date : 12-FEB-2025  
 -- Description : get Client Wise Invoice List.....  
 --Parameters : Exec [Usp_SC_GetAll_ClientInvoiceSummary]    
 -- =============================================  
 @PageNo INT = 1  
 ,@PageSize INT = 0  
 ,@CompanyID int =0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  SELECT ClientName,  
    Email,  
    Mobile,  
    TotalInvAmount,  
    --BalanceDue = TotalInvAmount - (SELECT SUM(PaymetApplied) FROM InvoiceMaster  WITH (NOLOCK) WHERE ClientID = CIA.ClientID),  
    BalanceDue = ISNULL(Convert(varchar(20),TotalInvAmount - (SELECT SUM(PaymetApplied) + ISNULL(Sum(DiscountAmt),0) FROM InvoiceMaster  WITH (NOLOCK) WHERE ClientID = CIA.ClientID)),'--'),  
    ClientID,      
    COUNT(1)OVER() AS TotalCount       
   FROM vw_SC_ClientInvoiceAmount CIA WITH (NOLOCK)  
   WHERE CIA.CompanyID = @CompanyID
    
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

