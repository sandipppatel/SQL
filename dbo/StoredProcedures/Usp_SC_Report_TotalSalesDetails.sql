  
CREATE PROCEDURE[Usp_SC_Report_TotalSalesDetails]  
 -- =============================================  
 -- Author  : Shailesh Desai  
 -- Create date : 12-FEB-2025  
 -- Description : get Total sales report summary.....  
 --Parameters : Exec [Usp_SC_Report_TotalSalesDetails] 0,'02/01/2017','04/23/2017'    
 -- =============================================  
   
 @ClientID INT = 0  
 ,@StartDate DATETIME = NULL  
 ,@EndDate DATETIME = NULL  
 ,@CompanyID INT  = 0
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
    
  IF @StartDate = NULL   
    BEGIN  
     SET @StartDate =DATEADD(DD,-1,GETDATE())  
    END   
  
   IF @EndDate = NULL   
    BEGIN  
     SET @EndDate = GETDATE()  
    END   
  
  Select  InvoiceMasterID,  
    InvoiceNo As InvoiceCode,  
    Amount AS TotalSaleAmt,  
    PaymentApplied = ISNULL((SELECT sum(InvPaymentAmount)  
       FROM CustomerPaymentDetail CPD WITH (NOLOCK)  
       WHERE CPD.InvoiceMasterID = CID.InvoiceMasterID),0.00),  
    DiscAmt = ISNULL((SELECT DiscountAmt  
         FROM InvoiceMaster IM WITH (NOLOCK)  
         WHERE IM.InvoiceMasterID = CID.InvoiceMasterID),0.00),   
    CM.ClientName,  
    CID.ClientID,  
    CID.InvoiceDate      
  FROM vw_SC_ClientAllInvoiceDetail CID WITH (NOLOCK)  
   Inner Join FinanceClientMaster CM WITH (NOLOCK) ON CM.FinanceClientID = CID.ClientID  
  Where  CAST( CID.InvoiceDate AS DATE)   
        BETWEEN  CAST(@StartDate AS DATE)  
         AND CAST(@EndDate AS DATE)    
  AND (((@ClientID IS NULL OR @ClientID = 0)  AND 1=1)  
   OR ((@ClientID IS NOT NULL AND @ClientID <> 0) AND CID.ClientID = @ClientID ))
   AND CID.CompanyID = @CompanyID
  
   Order By InvoiceDate desc  
      
    
  SET NOCOUNT OFF;  
  
 END TRY  
 BEGIN CATCH   
  IF @@ERROR <> 0  
  EXEC dbo.Usperrorhandling  
 END CATCH  
END

GO

