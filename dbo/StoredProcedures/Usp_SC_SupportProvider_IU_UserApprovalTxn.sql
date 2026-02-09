
CREATE PROCEDURE[Usp_SC_SupportProvider_IU_UserApprovalTxn]        
-- =============================================        
-- Author  : Haresh Kyada        
-- Create date : 14th SEPT 2022        
-- Description : User Approval     
-- exec    Usp_SC_SupportProvider_IU_UserApprovalTxn  104570,2,104562
-- =============================================        
--@UserApprovalTxnID INT= 0,       
@UserID INT=0        
,@StatusID INT=0        
,@ApprovedBy INT=0      
AS        
     BEGIN        
         BEGIN TRY        
             SET NOCOUNT ON;        
    DECLARE @ID INT = 0,@UserApprovalTxnID INT =0;        
       
   IF(@UserID>0)        
  BEGIN        
    IF NOT EXISTS(SELECT 1 FROM  UserApprovalTxn WITH(NOLOCK) WHERE UserID=@UserID)        
      BEGIN        
        INSERT INTO UserApprovalTxn(UserID,StatusID,LastReminderDate)        
        VALUES(@UserID,@StatusID,GETDATE())        
        SET @ID = IDENT_CURRENT('UserApprovalTxn');        
      END        
    --IF(@UserApprovalTxnID>0)    
    ELSE    
      BEGIN        
        UPDATE UserApprovalTxn        
      SET UserID=@UserID        
       ,StatusID=@StatusID        
       ,ApprovedBy=@ApprovedBy        
       ,ApprovedDate=GETDATE()        
      WHERE UserID=@UserID        
      SET @ID = @UserID       
      END    
       UPDATE UserMaster      
        SET IsActive=1      
        WHERE UserID = @UserID                
    END        
    SELECT @ID;        
	Print @ID
         END TRY        
         BEGIN CATCH        
             EXEC dbo.Usperrorhandling;        
         END CATCH;        
     END;

GO

