CREATE PROCEDURE [dbo].[Usp_SC_GetAll_Unread_CandidateNotification_Count]  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 17 JAN 2023  
-- Desc   : Get the list of notification for notification bar   
-- Command      : exec Usp_SC_GetAll_Unread_CandidateNotification_Count 12335  
-- =============================================   
@CandidateID INT = 0,  
@IsRead INT = 0  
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
						 WHERE RCN.CandidateID = @CandidateID   
				and NNM.NotificationType = 3  
				AND RCN.IsRead = @IsRead                          
             OPTION(RECOMPILE);  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;               
         END CATCH;  
     END;

GO

