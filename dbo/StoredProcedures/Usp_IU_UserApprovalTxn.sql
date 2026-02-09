
CREATE PROCEDURE [Usp_IU_UserApprovalTxn]  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 14th SEPT 2022  
-- Description : User Approval  
-- =============================================  
@UserApprovalTxnID INT= 0  
,@UserID INT=0  
,@StatusID INT=0  
,@ApprovedBy INT=0  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
    DECLARE @ID INT = 0;  
             IF(@UserID>0)  
    BEGIN  
     IF NOT EXISTS(SELECT 1 FROM  UserApprovalTxn WITH(NOLOCK) WHERE UserID=@UserID)  
      BEGIN  
       INSERT INTO UserApprovalTxn(UserID,StatusID,LastReminderDate)  
       VALUES(@UserID,@StatusID,GETDATE())  
       SET @ID = IDENT_CURRENT('UserApprovalTxn');  
      END  
     IF(@UserApprovalTxnID>0)  
      BEGIN  
       UPDATE UserApprovalTxn  
        SET UserID=@UserID  
         ,StatusID=@StatusID  
         ,ApprovedBy=@ApprovedBy  
         ,ApprovedDate=GETDATE()  
        WHERE UserApprovalTxnID=@UserApprovalTxnID  
        SET @ID = @UserApprovalTxnID  
      END  
    END  
    SELECT @ID;  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO

