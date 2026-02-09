

CREATE PROCEDURE[Usp_SC_GetAll_Candidate_Notification]  
-- =============================================  
-- Author  : Vishakha Thorave  
-- Create date : 17 JAN 2023  
-- Desc   : Get the list of notification for notification bar  
-- EXEC Usp_SC_GetAll_Candidate_Notification 12279  
  
-- =============================================  
--DECLARE   
@CandidateID INT = 0,  
@IsRead INT = 0,  
@PageNo INT=1,  
@PageSize INT=5  
  
AS  
     BEGIN  
         SET NOCOUNT ON;  
         BEGIN TRY  
             DECLARE @FirstRec INT;  
              
             DECLARE @ProfileURL VARCHAR(1000);  
             SELECT @ProfileURL = URLName  
             FROM WebsiteURL WITH (NOLOCK)  
             WHERE URLID = 1;  
  
    Declare @SiteUrl VARCHAR(200) = null;  
       --select @SiteUrl = KeyValue from AppConfig where KeyText ='SiteUrl' and ClientID IS NULL   
  
    IF @PageSize IS NULL   
                 BEGIN  
                     SET @PageSize = 10;  
                 END;  
             DECLARE @firstRecord INT;  
             SET @firstRecord = (@pageNo - 1) * @pageSize;  
  
    SELECT RTNCloudNotificationID  
    INTO #Tmp  
    FROM  RTNCloudNotification RCN WITH(NOLOCK)  
    WHERE   
    RCN.CandidateID = @CandidateID  
    --RCN.IsRead = @IsRead                          
             ORDER BY RCN.IsRead ASC, RCN.RTNCloudNotificationID DESC  
    OFFSET @FIRSTRECORD ROWS  
             FETCH NEXT @PAGESIZE ROWS ONLY   
  
  
     SELECT   
     NotificationRequestDateTime,  
     RCN.CandidateID,  
     NNM.NotificationID,  
     NNM.NotificationName,  
     NS.MessageTitle,  
     NotificationMessage = (CASE  
                            WHEN NNM.NotificationName = 'Candidate Job Alert'  
                            THEN (REPLACE(REPLACE(NS.MessageBody, '#Count#', ISNULL(RCN.Count, '')),'#AlertName#', ISNULL(JA.AlertName, '')))   
       --                      WHEN RCN.NotificationID = 7  
       --                      THEN REPLACE(REPLACE(REPLACE(NS.MessageBody, '#Member name#', ISNULL(CMP.FirstName, '')+' '+ISNULL(CMP.LastName, '')),   
       --'#new member role#', ISNULL(CRM.CommunityRoleText, '')), '#community name#', ISNULL(CC.CommunityClientName, ''))                 
                        END),  
     RCN.IsRead,  
     RCN.RTNCloudNotificationID,  
     JA.CandidateJobAlertID JobAlertID,  
     COUNT(1) OVER() AS TotalCount  
             FROM #Tmp T  
    INNER JOIN RTNCloudNotification RCN WITH(NOLOCK)   
     ON RCN.RTNCloudNotificationID=t.RTNCloudNotificationID  
    INNER JOIN NotificationNameMaster NNM WITH (NOLOCK)   
     ON NNM.NotificationID = RCN.NotificationID  
                INNER JOIN NotificationSetting NS WITH (NOLOCK)   
     ON NS.NotificationSettingID = NNM.NotificationSettingID  
    INNER JOIN CandidateJobAlert JA WITH (NOLOCK)  
        ON JA.CandidateJobAlertID = RCN.JobAlertID  
             WHERE   
    RCN.CandidateID = @CandidateID                          
             ORDER BY RCN.NotificationRequestDateTime DESC  
     
   UPDATE RTNCloudNotification SET IsRead=1 WHERE RTNCloudNotificationID IN(SELECT RTNCloudNotificationID FROM #tmp)  
   DROP Table #tmp  
               
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;               
         END CATCH;  
     END;

GO

