    
CREATE VIEW [dbo].[vw_SC_ClientInvoiceAmount]    
AS    
     SELECT FCM.ClientName,    
            Email =    
     (    
     SELECT TOP 1 Email    
     FROM ClientMaster CM WITH (NOLOCK)    
      INNER JOIN FinanceSourceProsClientMapping Map WITH (NOLOCK) ON Map.ClientID = CM.ClientID    
     WHERE Map.FinanceClientID = FCM.FinanceClientID    
     ),    
            Mobile =    
     (    
     SELECT TOP 1 Mobile    
     FROM ClientMaster CM WITH (NOLOCK)    
      INNER JOIN FinanceSourceProsClientMapping Map WITH (NOLOCK) ON Map.ClientID = CM.ClientID    
     WHERE Map.FinanceClientID = FCM.FinanceClientID    
     ),    
            ISNULL(SUM(dbo.InvoiceDetail.Amount), 0) AS TotalInvAmount,    
            FCM.FinanceClientID AS ClientID,  
   dbo.InvoiceMaster.CompanyID AS CompanyID  
     FROM dbo.FinanceClientMaster FCM WITH (NOLOCK)    
          LEFT OUTER JOIN dbo.InvoiceMaster WITH (NOLOCK) ON dbo.InvoiceMaster.ClientID = FCM.FinanceClientID    
          LEFT OUTER JOIN dbo.InvoiceDetail WITH (NOLOCK) ON dbo.InvoiceDetail.InvoiceMasterID = dbo.InvoiceMaster.InvoiceMasterID    
     WHERE FCM.IsActive = 1  
     GROUP BY fcm.ClientName,    
              FCM.FinanceClientID,  
     dbo.InvoiceMaster.CompanyID;

GO

