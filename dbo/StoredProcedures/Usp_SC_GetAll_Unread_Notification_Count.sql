
CREATE PROCEDURE[Usp_SC_GetAll_Unread_Notification_Count]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 17 JAN 2023
-- Desc			: Get the list of notification for notification bar
-- =============================================
--DECLARE 
@CommunityMemberID INT = 0,
@CommunityClientID INT = 0,
@IsRead	INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
             DECLARE @Cnt INT;
            
            

             SELECT 
				
				 COUNT(0) AS TotalCount
             FROM RTNCloudNotification RCN
				INNER JOIN NotificationNameMaster NNM WITH (NOLOCK) 
					ON NNM.NotificationID = RCN.NotificationID
                INNER JOIN NotificationSetting NS WITH (NOLOCK) 
					ON NS.NotificationSettingID = NNM.NotificationSettingID 
             WHERE RCN.CommunityMemberID = @CommunityMemberID
				AND RCN.CommunityClientID = @CommunityClientID
				AND RCN.IsRead = @IsRead                        
             OPTION(RECOMPILE);
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;             
         END CATCH;
     END;

GO

