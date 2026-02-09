
CREATE PROCEDURE [usp_Service_App_Update_TalentArborNotification] 
/*
Author         : Toseef
Created On     : 03 May 2024
Description    : Update record of Sent notification.
Parameters     : exec [usp_Service_Update_SourceProsNotification]
*/
--DECLARE
@RTNCloudNotificationID INT = 0,
@IsSend bit = 0,
@TalentChannelId INT = 0  -- Add a default value if necessary

AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;
        DECLARE @Time DATETIME= GETDATE()
        
        -- Check for NULL @TalentChannelId
        IF @TalentChannelId = 2
        BEGIN
            EXEC TalentArbor.dbo.[usp_Service_App_Update_SourceAbledNotification] @RTNCloudNotificationID, @IsSend
        END
        ELSE
        BEGIN
            EXEC TalentArbor.dbo.[usp_Service_App_Update_SourceProsNotification] @RTNCloudNotificationID, @IsSend
        END

        SET NOCOUNT OFF;
    END TRY
    BEGIN CATCH
        -- Call a procedure to handle errors
        EXEC uspErrorHandling;
    END CATCH;
END;

GO

