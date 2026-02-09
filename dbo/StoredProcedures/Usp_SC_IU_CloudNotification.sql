
CREATE PROCEDURE[Usp_SC_IU_CloudNotification]
--=============================================
--	Author		: Aravindhan
--	Created On	: 26/08/2022
--	Description	: When candidate status changed then notification is fired.
--=============================================

@IsSend bit, 
@UserID INT = 0, 
@CandidateID INT = 0, 
@CandidateName VARCHAR(100), 
@RequirementID INT = 0, 
@RequirementCode VARCHAR(50), 
@NotificationRequestDateTime datetime, 
@NotificationID INT = 0, 
@SendDatetime datetime, 
@CompanyID INT = 0, 
@IsRead bit, 
@NotificationOpenUrl VARCHAR(500), 
@CloudNotificationTypeID INT = 0
--=============================================
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
            
			INSERT  INTO [dbo].[CloudNotification]
           ([IsSend]
           ,[UserID]
           ,[CandidateID]
           ,[CandidateName]
           ,[RequirementID]
           ,[RequirementCode]
           ,[NotificationRequestDateTime]
           ,[NotificationID]
           ,[SendDatetime]
           ,[CompanyID]
           ,[IsRead]
           ,[NotificationOpenUrl]
           ,[CloudNotificationTypeID])
     VALUES
           (@IsSend,  
           @UserID,   
           @CandidateID,  
           @CandidateName,   
           @RequirementID,  
           @RequirementCode,   
           @NotificationRequestDateTime,  
           @NotificationID,   
           @SendDatetime,  
           @CompanyID,  
           @IsRead,   
           @NotificationOpenUrl,  
           @CloudNotificationTypeID   )
            
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

