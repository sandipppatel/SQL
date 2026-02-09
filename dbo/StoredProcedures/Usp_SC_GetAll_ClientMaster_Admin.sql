  
CREATE PROCEDURE [Usp_SC_GetAll_ClientMaster_Admin]  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 20 OCT 2022  
-- Description : Get All Record of Client Master for Rangam admin in TalentArbor  
-- EXEC Usp_SC_GetAll_ClientMaster_Admin 1,10,NULL,'CreatedDate',1  
-- =============================================  
@PageNo            INT          = 1,  
@PageSize          INT          = 10,  
@SearchString      VARCHAR(100) = NULL,  
@OrderBy           VARCHAR(50)  = 'CreatedDate',  
@SortBy            BIT          = 1 --Asc=0 ,desc=1  
AS  
    BEGIN  
  BEGIN TRY  
   SET NOCOUNT ON;  
              
   IF(@PageSize = 0)  
    BEGIN  
     SET @PageSize = 10;  
                END;  
   IF(@OrderBy IS NULL)  
    BEGIN  
     SET @OrderBy='CreatedDate'  
    END  
                  
    DECLARE @firstRecord INT;  
                SET @firstRecord = (@pageNo - 1) * @pageSize;  
                      
    SELECT CM.ClientID  
     ,CM.ClientName  
     ,CSM.ClientStatusMasterText  
     ,PrimaryContact.ClientHiringManagerName  
     ,CM.Email  
     ,Plans.DisplayPlanName  
     ,Plans.PriceValue  
     ,Plans.IntervalUnit   
     ,TotalJob=ISNULL(SACount.TotalJob,0)+ISNULL(SPCount.TotalJob,0)  
     ,OpenJob=ISNULL(SACount.OpenJob,0)+ISNULL(SPCount.OpenJob,0)  
     ,ClosedJob=ISNULL(SACount.ClosedJob,0)+ISNULL(SPCount.ClosedJob,0)  
     ,TalentChannleTxns = STUFF((SELECT distinct CONCAT(',',CNLTxn.TalentChannelID)  
       FROM ClientTalentChannelTxn CNLTxn WITH (NOLOCK)                                                     
        WHERE CNLTxn.ClientID= CM.ClientID  
       FOR XML PATH('')  
       ), 1, 1, '')  
     ,LogoImage  
     ,LogoName  
     ,LogoType  
     ,TotalCount=Count(0) OVER()  
    FROM ClientMaster  CM  
    LEFT JOIN (  
     SELECT Email,ClientID,ClientHiringManagerName,Row_number()Over(Partition By email Order by email ASC)RowNum  
     FROM  ClientHiringManagerMaster  CHHM WITH(NOLOCK)  
   
     )PrimaryContact ON PrimaryContact.ClientID=CM.ClientID and PrimaryContact.email=CM.Email   
    LEFT JOIN vw_SC_ClientJobCount SACount WITH(NOLOCK)  
     ON SACount.ClientID=CM.ClientID  
    LEFT JOIN vw_SC_ClientJobCount SPCount WITH(NOLOCK)  
     ON SPCount.SAClientID=CM.ClientID  
    LEFT JOIN(  
     SELECT ClientID  
      ,ClientStatusMasterId  
      ,ROW_NUMBER()OVER(PARTITION BY ClientID ORDER BY CreatedDate DESC)RowNum  
     FROM ClientStatusTxn CSTxn WITH(NOLOCK)  
    )ClientStatus ON ClientStatus.ClientID=CM.ClientID AND ClientStatus.RowNum=1  
    LEFT JOIN ClientStatusMaster CSM WITH(NOLOCK)  
     ON CSM.ClientStatusMasterId=ISNULL(ClientStatus.ClientStatusMasterId,1)  
    LEFT JOIN (  
     SELECT SETxn.EmployerID  
       ,SEH.InvoiceNumber  
       ,SP.DisplayPlanName  
       ,SBC.IntervalUnit  
       ,SPPTxn.PriceValue  
      FROM SubscriptionEmployerTxn SETxn WITH(NOLOCK)  
      INNER JOIN SubscriptionPlanPriceTxn SPPTxn WITH(NOLOCK)  
       ON SETxn.SubscriptionPlanID = SPPTxn.SubscriptionPlanID  
      LEFT JOIN SubscriptionEmployerTxnHistory SEH WITH(NOLOCK)  
       ON SEH.SubscriptionEmployerTxnID=SETxn.SubscriptionEmployerTxnID  
      LEFT JOIN SubscriptionEmployerTxnReferenceManual SETR WITH(NOLOCK)  
       ON SETR.SubscriptionEmployerTxnHistoryID=SEH.SubscriptionEmployerTxnHistoryID  
      LEFT JOIN PaypalSubscriberDetail PSD WITH(NOLOCK)  
       ON PSD.PaypalSubscriberDetailID=SETR.PaypalSubscriberDetailID  
      LEFT JOIN SubscriptionEmployerTxnReference SER WITH(NOLOCK)  
       ON SER.SubscriptionEmployerTxnHistoryID=SEH.SubscriptionEmployerTxnHistoryID  
      LEFT JOIN SubscriptionPaypalResponse SRP WITH(NOLOCK)  
       ON SRP.SubscriptionPaypalResponselD=SER.SubscriptionPaypalResponseID  
      LEFT JOIN SubscriptionPlan SP WITH(NOLOCK)  
       ON SP.SubscriptionPlanID=SETxn.SubscriptionPlanID  
      LEFT JOIN SubscriptionBillingCycle SBC WITH(NOLOCK)  
       ON SBC.SubscriptionPlanID=SP.SubscriptionPlanID  
      LEFT JOIN SubscriptionPlanTxn SPT WITH(NOLOCK)  
       ON SPT.SubscriptionPlanID=SP.SubscriptionPlanID  
       CROSS APPLY (SELECT TOP 1 SubscriptionEmployerTxnHistoryID FROM SubscriptionEmployerTxnHistory  
          WHERE SubscriptionEmployerTxnID = SETxn.SubscriptionEmployerTxnID  
          ORDER BY CreatedDate DESC) SETH  
  
     WHERE CAST(GETUTCDATE() as date) BETWEEN CAST(SEH.StartDate as date) AND CAST(SEH.EndDate as date)  
     
   
    )Plans ON Plans.EmployerID=CM.ClientID   
    LEFT JOIN ClientLogoTxn CLTxn WITH(NOLOCK)  
     ON CLTxn.ClientID=CM.ClientID  
      
    WHERE(((@SearchString <> ''  
                             AND @SearchString IS NOT NULL)  
                            AND cm.ClientName LIKE '%'+@SearchString+'%')  
                           OR ((@SearchString IS NULL  
                                OR @SearchString = '')  
                               AND (1 = 1)))                            
                     ORDER BY CASE  
                                  WHEN @OrderBy = 'CreatedDate'  
                                       AND @SortBy = 0  
                                  THEN cm.CreatedDate  
                              END ASC,  
                              CASE  
                                  WHEN @OrderBy = 'CreatedDate'  
                                       AND @SortBy = 1  
                                  THEN cm.CreatedDate  
                              END DESC  
                     OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY  
                     OPTION(RECOMPILE);  
                  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO

