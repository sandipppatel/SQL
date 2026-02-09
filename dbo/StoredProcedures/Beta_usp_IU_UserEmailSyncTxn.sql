  
  
CREATE PROCEDURE  [dbo].[Beta_usp_IU_UserEmailSyncTxn]  
 -- =============================================  
 -- Author :DRASHTI PATEL   
 -- Create date : 04/11/2025  
 -- Description : Insert or update UserEmailSyncTxn for individual   
 -- Parameters : Exec [Beta_usp_IU_UserEmailSyncTxn]   
 -- Updated by :   
   
 -- =============================================  
 @UserID INT = 0  
,@IsEmailSync BIT = NULL  
,@ModifiedBy INT = NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  DECLARE @ID INT =0;  
  IF(@UserID > 0)  
  BEGIN   
    IF(NOT EXISTS (  
       SELECT 1  
       FROM UserEmailSyncTxn WITH (NOLOCK)  
       WHERE UserID = @UserID))  
      BEGIN  
       INSERT INTO [dbo].[UserEmailSyncTxn]  
             ([UserID]  
             ,[IsEmailSync]  
             --,[AzureUserID]  
             ,[CreatedDate]  
             ,[CreatedBy])  
       VALUES  
             (@UserID  
             ,@IsEmailSync  
             --,<AzureUserID, varchar(200),>  
             ,GETDATE()  
             ,@ModifiedBy)   
       SET @ID = IDENT_CURRENT('UserEmailSyncTxn');  
      END;  
    ELSE IF(EXISTS (  
       SELECT 1  
       FROM UserEmailSyncTxn WITH (NOLOCK)  
       WHERE UserID = @UserID))  
      BEGIN  
       UPDATE [dbo].[UserEmailSyncTxn]  
         SET [IsEmailSync] = @IsEmailSync  
            --,[AzureUserID] = <AzureUserID, varchar(200),>  
            ,[ModifiedDate] = GETDATE()  
            ,[ModifiedBy] = @ModifiedBy  
       WHERE [UserID] = @UserID  
       SET @ID = (SELECT UserEmailSyncID FROM UserEmailSyncTxn WITH (NOLOCK) WHERE UserID = @UserID);  
      END;  
  
   --If @IsEmailSync = 1 then update tables [FromEmailMaster] and [UserCompanyTxn] where personal email is already bind.  
   /*IF(@IsEmailSync = 1)  
   BEGIN  
    DECLARE @FromEmailID INT =0;  
  
    SELECT top(1) @FromEmailID = FromEmailID FROM FromEmailMaster WITH (NOLOCK)  
    WHERE  UserID = @UserID AND   
    Email = (Select UserEmail From UserMaster WITH (NOLOCK) Where UserID = @UserID);  
  
    IF(@FromEmailID > 0)  
    BEGIN  
     --Update FromEMailMaster to IsActive = 1   
     UPDATE [dbo].[FromEmailMaster]  
       SET [IsActive] = 1  
     WHERE FromEmailID = @FromEmailID  
  
     --Update UserCompanyTxn to IsActive = 1   
     UPDATE [dbo].[UserCompanyTxn]  
       SET [IsActive] = 1  
     WHERE FromEmailID = @FromEmailID  
  
     SELECT @ID;  
    END  
    ELSE  
    BEGIN  
     SELECT -1;  
    END;  
   END;*/  
   SELECT @ID;  
  END  
  
 END TRY  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

