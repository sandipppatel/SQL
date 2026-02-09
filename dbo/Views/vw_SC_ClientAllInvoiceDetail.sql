CREATE VIEW [dbo].[vw_SC_ClientAllInvoiceDetail]  
AS  
SELECT        dbo.InvoiceMaster.InvoiceNo, dbo.InvoiceMaster.InvoiceDate,   
    --dbo.InvoiceMaster.InvoiceDate AS DueDate,   
    DATEADD(day,ISNULL(dbo.InvoiceMaster.Terms,0),dbo.InvoiceMaster.InvoiceDate) AS DueDate,  
    ISNULL(SUM(dbo.InvoiceDetail.Amount), 0) AS Amount,  
    dbo.InvoiceMaster.DiscountAmt AS DiscountAmt,  
    ISNULL(SUM(dbo.InvoiceDetail.Amount), 0) - ISNULL(dbo.InvoiceMaster.DiscountAmt,0) AS OpenBalance,  
    dbo.InvoiceMaster.ClientID,  
    dbo.InvoiceMaster.InvoiceMasterID,   
                dbo.InvoiceMaster.Terms,   
    dbo.InvoiceMaster.PaymetApplied ,
	dbo.InvoiceMaster.CompanyID
  
FROM            dbo.InvoiceMaster   WITH(NOLOCK) INNER JOIN  
                         dbo.InvoiceDetail   WITH(NOLOCK) ON dbo.InvoiceMaster.InvoiceMasterID = dbo.InvoiceDetail.InvoiceMasterID  
GROUP BY dbo.InvoiceMaster.InvoiceNo, dbo.InvoiceMaster.InvoiceDate,   
   dbo.InvoiceMaster.ClientID, dbo.InvoiceMaster.InvoiceMasterID,   
   dbo.InvoiceMaster.Terms,dbo.InvoiceMaster.PaymetApplied  
   ,dbo.InvoiceMaster.DiscountAmt,dbo.InvoiceMaster.CompanyID

GO

