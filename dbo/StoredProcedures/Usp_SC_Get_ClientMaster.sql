  
    
CREATE PROCEDURE [Usp_SC_Get_ClientMaster]    
--Author  : Haresh Kyada    
--Updated NO : 21 OCT 2022    
--Description: Get the client master detail for rangam admin to display the information and update and approve this client    
@ClientID INT=0    
AS    
     BEGIN    
         BEGIN TRY    
                
   DECLARE @TotHired INT=0    
       
   SELECT @TotHired = COUNT(0)    
            FROM dbo.Selection AS S WITH (NOLOCK)    
    INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
    INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
    INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
    LEFT JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
    LEFT JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
    INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID    
    LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
    LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
    LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
    INNER JOIN RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
       INNER JOIN vw_SC_AddressDetail RLoc WITH (NOLOCK) ON RLoc.AddressID = ReqLocation.AddressID    
                      
            WHERE EPSD.EmploymentProjectStatusMasterID IN (1,3,6,8,9,11,12,13) --Current,Project completed,Contractor resignation,Terminated,Converted to Hire,Direct Hired,Transferred , selected for conversion      
    AND RST.StatusID <> 7    
    AND RM.ClientID = @ClientID    
    
   SELECT CM.ClientID    
    ,CM.ClientName    
    ,CSM.ClientStatusMasterText    
    ,CSM.ClientStatusMasterId    
    ,Plans.DisplayPlanName    
    ,Plans.IntervalUnit    
    ,CTM.ClientType ClientTypeText    
    ,AdminUser=ISNULL(Users.AdminUser,0)    
    ,HiringManagerUser=ISNULL(Users.HiringManagerUser,0)    
    ,TotalUser=ISNULL(Users.TotalUser,0)    
    ,TalentChannleTxns = STUFF((SELECT distinct CONCAT(',',CNLTxn.TalentChannelID)    
      FROM ClientTalentChannelTxn CNLTxn WITH (NOLOCK)                                                       
       WHERE CNLTxn.ClientID= CM.ClientID    
      FOR XML PATH('')    
      ), 1, 1, '')    
    ,TotalJob=ISNULL(SACount.TotalJob,0)+ISNULL(SPCount.TotalJob,0)    
    ,ScannedJob=ISNULL(Scanned.ScannedJob,0)    
    ,IndicatorAlert=ISNULL(alert.IndicatorAlert,0)    
    ,Contractors=@TotHired    
    ,CMSP.SourceProsClientID    
    ,SourceProsClientName=SPClient.ClientName    
    ,CTRTxn.TrainingTypeMasterID    
    ,IsInterviewTrainningRequired=CASE WHEN CTRTxn.TrainingTypeMasterID=1 THEN 1 ELSE 0 END    
   FROM ClientMaster  CM    
   LEFT JOIN ClientTypeMaster CTM WITH(NOLOCK)    
    ON CTM.ClientTypeID=CM.ClientTypeID    
   LEFT JOIN (    
    SELECT MRT.ClientID    
    ,AdminUser=SUM(CASE WHEN MRT.RoleID=9 Then 1 ELSE 0 END)    
    ,HiringManagerUser=SUM(CASE WHEN MRT.RoleID=13 Then 1 ELSE 0 END)    
    ,TotalUser=COUNT(MRT.UserID)    
    FROM ManageUserRoleTxn MRT WITH(NOLOCK)    
    WHERE MRT.ClientID=@ClientID    
    GROUP BY MRT.ClientID    
   )Users ON Users.ClientID=CM.ClientID    
   LEFT JOIN(    
    SELECT ClientID    
     ,ClientStatusMasterId    
     ,ROW_NUMBER()OVER(PARTITION BY ClientID ORDER BY CreatedDate DESC)RowNum    
    FROM ClientStatusTxn CSTxn WITH(NOLOCK)    
   )ClientStatus ON ClientStatus.ClientID=CM.ClientID AND ClientStatus.RowNum=1    
   LEFT JOIN ClientStatusMaster CSM WITH(NOLOCK)    
    ON CSM.ClientStatusMasterId=ISNULL(ClientStatus.ClientStatusMasterId,1)    
   LEFT JOIN vw_SC_ClientJobCount SACount WITH(NOLOCK)    
     ON SACount.ClientID=CM.ClientID    
   LEFT JOIN vw_SC_ClientJobCount SPCount WITH(NOLOCK)    
    ON SPCount.SAClientID=CM.ClientID    
    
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
     AND SETxn.EmployerID=@ClientID    
   )Plans ON Plans.EmployerID=CM.ClientID    
   LEFT JOIN ( SELECT CM.ClientID,Count(JScore.JobCollectionID) as ScannedJob    
    FROM JobScrapingCompany JSC WITH(NOLOCK)    
    INNER JOIN ClientMaptoScrapingCompany CMSC WITH(NOLOCK)    
     ON CMSC.JobScrapingCompanyID=JSC.JobScrapingCompanyID    
    INNER JOIN ClientMaster CM WITH(NOLOCK)    
     ON CM.ClientID=CMSC.ClientID    
    INNER JOIN JobCollection JC WITH(NOLOCK)    
     ON JC.JobScrapingCompanyID=JSC.JobScrapingCompanyID    
    INNER JOIN JobCollectionScore JScore WITH(NOLOCK)    
     ON JScore.JobCollectionID=JC.JobCollectionID    
    WHERE  CM.ClientID=@ClientID    
    GROUP BY CM.ClientID,CM.ClientName    
   )Scanned ON Scanned.ClientID=CM.ClientID    
   LEFT JOIN (SELECT CM.ClientID,CM.ClientNAme,Count(SS.SubscribeScoreID) as IndicatorAlert    
     FROM SubscribeScore SS WITH (NOLOCK)     
     INNER JOIN SubscribeScoreScheduleTxn Sch WITH(NOLOCK)    
     ON SS.SubscribeScoreID = Sch.SubscribeScoreID    
     INNER JOIN Schedule Sc WITH(NOLOCK)    
     ON Sc.ScheduleId = Sch.ScheduleId    
     INNER JOIN ClientMaptoScrapingCompany CMSC WITH(NOLOCK)    
      ON CMSC.JobScrapingCompanyID=SS.JobScrapingCompanyID    
    INNER JOIN ClientMaster CM WITH(NOLOCK)    
      ON CM.ClientID=CMSC.ClientID    
    WHERE  CM.ClientID=@ClientID    
    GROUP BY CM.ClientID,CM.ClientName    
   )alert ON alert.ClientID=CM.ClientID    
   LEFT JOIN ClientMappingWithSourcePros CMSP WITH(NOLOCK)    
    ON CMSP.SourceAbledClientID=CM.ClientID    
   LEFT JOIN ClientMaster SPClient WITH(NOLOCK)    
    ON SPClient.ClientID=CMSP.SourceProsClientID    
   LEFT JOIN ClientTrainingRequiredTxn CTRTxn WITH(NOLOCK)    
    ON CTRTxn.ClientID=CM.ClientID AND CTRTxn.TrainingTypeMasterID=1 --Interview Training Type    
   WHERE CM.ClientID=@ClientID    
    
          
   END TRY    
         BEGIN CATCH    
             EXEC uspErrorHandling;    
         END CATCH;    
     END;

GO

