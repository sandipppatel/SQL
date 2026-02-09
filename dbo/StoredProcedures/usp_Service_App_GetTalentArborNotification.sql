
CREATE PROCEDURE [usp_Service_App_GetTalentArborNotification] 
/*
Author       : Toseef Khilji
Created On   : 16 May 2024
Description  : Fetch records for notification
Parameters   : exec [usp_Service_App_GetTalentArborNotification] 60
---Change History---
--Sr.No     Updated date       Updated By                  Description 
*/
--DECLARE
@Interval INT = 0  ---- Interval should be considered as minutes.
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;

        DECLARE @Time DATETIME = GETDATE();

        -- First Query: From current database
        SELECT 
            CN.RTNCloudNotificationID,
            UT.DeviceTokenID AS TokenID,
            REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(NS.MessageBody, '#CandidateName#', ISNULL(CM.CandidateName, '')), '#ReqCode#', ISNULL(JTM.JobTitleText, '')), '#CandidateFirstName#', LEFT(ISNULL(CM.CandidateName, ''), CHARINDEX(' ', ISNULL(CM.CandidateName, '')))), '#ReqID#', ISNULL(CN.RequirementId, '')), '#CandidateID#', ISNULL(CN.CandidateID, '')), '#ActionID#', ISNULL(CN.ActionID, '')) AS MsgBody,
            REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(NS.MessageTitle, '#CandidateName#', ISNULL(CM.CandidateName, '')), '#ReqCode#', ISNULL(JTM.JobTitleText, '')), '#CandidateFirstName#', LEFT(ISNULL(CM.CandidateName, ''), CHARINDEX(' ', ISNULL(CM.CandidateName, '')))), '#ReqID#', ISNULL(CN.RequirementId, '')), '#CandidateID#', ISNULL(CN.CandidateID, '')), '#ActionID#', ISNULL(CN.ActionID, '')) AS MsgTitle,
            OSPlateform AS Platform,
            UT.AppName,
            3 AS TalentChannelID
        FROM RTNCloudNotification CN WITH(NOLOCK)
        INNER JOIN CandidateTokenTxn UT WITH (NOLOCK) ON UT.CandidateID = CN.CandidateID
        INNER JOIN NotificationNameMaster NNM WITH (NOLOCK) ON NNM.NotificationID = CN.NotificationID
        INNER JOIN NotificationSetting NS WITH (NOLOCK) ON NS.NotificationSettingID = NNM.NotificationSettingID
        INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = CN.RequirementID
        INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
        INNER JOIN vw_CandidateBasicDetail CM WITH(NOLOCK) ON CM.CandidateID = CN.CandidateID
        WHERE UT.IsActive = 1
              AND CONVERT(DATETIME, CN.NotificationRequestDateTime) <= @Time
              AND CN.IsSend = 0
              AND CN.SendDatetime IS NULL
              AND ISNULL(CN.ActionID, 0) IN (0, 3, 5)
              AND UT.AppName = 'TalentArbor'
              AND UT.DeviceTokenID IS NOT NULL
              AND CN.NotificationID IN (10, 11, 12)
        
        UNION ALL
        
        -- Second Query: From another database
        SELECT 
            CN.RTNCloudNotificationID,
            UT.DeviceTokenID AS TokenID,
            REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(NS.MessageBody, '#CandidateName#', ISNULL(CM.CandidateName, '')), '#ReqCode#', ISNULL(JTM.JobTitleText, '')), '#CandidateFirstName#', LEFT(ISNULL(CM.CandidateName, ''), CHARINDEX(' ', ISNULL(CM.CandidateName, '')))), '#ReqID#', ISNULL(CN.RequirementId, '')), '#CandidateID#', ISNULL(CN.CandidateID, '')), '#ActionID#', ISNULL(CN.ActionID, '')) AS MsgBody,
            REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(NS.MessageTitle, '#CandidateName#', ISNULL(CM.CandidateName, '')), '#ReqCode#', ISNULL(JTM.JobTitleText, '')), '#CandidateFirstName#', LEFT(ISNULL(CM.CandidateName, ''), CHARINDEX(' ', ISNULL(CM.CandidateName, '')))), '#ReqID#', ISNULL(CN.RequirementId, '')), '#CandidateID#', ISNULL(CN.CandidateID, '')), '#ActionID#', ISNULL(CN.ActionID, '')) AS MsgTitle,
            OSPlateform AS Platform,
            UT.AppName,
            2 AS TalentChannelID
        FROM [SourceAbled].[dbo].[RTNCloudNotification] CN WITH(NOLOCK)
        INNER JOIN [SourceAbled].[dbo].[CandidateTokenTxn] UT WITH (NOLOCK) ON UT.CandidateID = CN.CandidateID
        INNER JOIN [SourceAbled].[dbo].[NotificationNameMaster] NNM WITH (NOLOCK) ON NNM.NotificationID = CN.NotificationID
        INNER JOIN [SourceAbled].[dbo].[NotificationSetting] NS WITH (NOLOCK) ON NS.NotificationSettingID = NNM.NotificationSettingID
        INNER JOIN [SourceAbled].[dbo].[RequirementMaster] RM WITH (NOLOCK) ON RM.RequirementID = CN.RequirementID
        INNER JOIN [SourceAbled].[dbo].[JobTitleMaster] JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
        INNER JOIN [SourceAbled].[dbo].[vw_CandidateBasicDetail] CM WITH(NOLOCK) ON CM.CandidateID = CN.CandidateID
        WHERE UT.IsActive = 1
              AND CONVERT(DATETIME, CN.NotificationRequestDateTime) <= @Time
              AND CN.IsSend = 0
              AND ISNULL(CN.IsAttempt, 0) = 0
              AND UT.AppName = 'TalentArbor'
              AND UT.DeviceTokenID IS NOT NULL
              AND ISNULL(CN.ActionID, 0) IN (0, 3, 5)
              AND CN.NotificationID IN (10, 11, 12)
              AND UT.UserType = 5;
        
        SET NOCOUNT OFF;
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
END;

GO

