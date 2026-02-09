
CREATE PROCEDURE[Usp_SC_GetAll_SupportProvider_Notification]
-- =============================================
-- Author		: Vishakha Thorave
-- Create date	: 17 JAN 2023
-- Desc			: Get the list of notification for notification bar
-- EXEC Usp_SC_GetAll_SupportProvider_Notification 12245

-- ============================================
@UserId INT = 0,
@IsRead	INT = 0,
@PageNo INT = 1,
@PageSize INT = 5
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
				RCN.UserID = @UserId
				--RCN.IsRead = @IsRead                        
             ORDER BY RCN.IsRead ASC, RCN.RTNCloudNotificationID DESC
			 OFFSET @FIRSTRECORD ROWS
             FETCH NEXT @PAGESIZE ROWS ONLY 


             SELECT 
				 NotificationRequestDateTime,
				 RCN.CandidateID,
				 RCN.ParticipantID,
				 RCN.CommunityEventID,
				 Coalesce (RCN.JobAlertID,0) JobAlertID,
				 NNM.NotificationID,
				 NNM.NotificationName,
				 NS.MessageTitle,
				 NotificationMessage =
				 (CASE
                       WHEN RCN.NotificationID = 67
							THEN (REPLACE(REPLACE(NS.MessageBody, '#Count#', ISNULL(RCN.Count, '')),'#AlertName#', ISNULL(JA.AlertName, '')))                                  
					   WHEN RCN.NotificationID = 69 
							THEN (REPLACE(NS.MessageBody, '#SiteUrl#', ISNULL(@SiteUrl, '')))
						WHEN RCN.NotificationID = 70 
						    THEN (REPLACE(NS.MessageBody, '#SiteUrl#', ISNULL(@SiteUrl, '')))									
				END),
				 RCN.IsRead,
				 RCN.RTNCloudNotificationID
				 ,COUNT(1) OVER() AS TotalCount
             FROM #Tmp T
				INNER JOIN RTNCloudNotification RCN WITH(NOLOCK) 
					ON RCN.RTNCloudNotificationID=t.RTNCloudNotificationID
				INNER JOIN NotificationNameMaster NNM WITH (NOLOCK) 
					ON NNM.NotificationID = RCN.NotificationID
                INNER JOIN NotificationSetting NS WITH (NOLOCK) 
					ON NS.NotificationSettingID = NNM.NotificationSettingID
			    LEFT Join SupportProviderJobAlert JA WITH (NOLOCK)
				   ON RCN.JobAlertID = JA.SupportProviderJobAlertID
             WHERE 
				RCN.UserID = @UserId 
				and NNM.NotificationType = 5                         
             ORDER BY RCN.NotificationRequestDateTime DESC
			
			UPDATE RTNCloudNotification SET IsRead=1 WHERE RTNCloudNotificationID IN(SELECT RTNCloudNotificationID FROM #tmp)
			DROP Table #tmp
             
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;             
         END CATCH;
     END;

GO

