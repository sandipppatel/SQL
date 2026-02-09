
CREATE PROCEDURE[Usp_SC_SupportProvider_DeclineInvitation]      
-- =============================================      
-- Author  : Vishakha Thorave      
-- Create date : 6 may 2024     
-- Description : Decline invation for Provider join team     
-- EXEC Usp_SC_SupportProvider_DeclineInvitation 48  
-- =============================================      
@UserID INT = 0       
AS      
     BEGIN      
         BEGIN TRY      
             SET NOCOUNT ON;      
    
  DECLARE @ID INT = 0;  
    
   IF(@UserID>0)        
    BEGIN      
     IF NOT EXISTS(SELECT 1 FROM UserInvite WHERE UserID=@UserID)      
      BEGIN     
      INSERT INTO UserInvite(userid,IsDeclined) values (@UserID,1)          
      SET @ID = IDENT_CURRENT('UserInvite');      
      END      
     ELSE    
      BEGIN      
     UPDATE UserInvite      
     SET    
       IsDeclined = 1      
     where UserID = @UserID      
     select @ID = UserInviteID from UserInvite WHERE UserID=@UserID      
      END      
    END      
   SELECT @ID;      
         END TRY      
         BEGIN CATCH      
             EXEC dbo.Usperrorhandling;      
         END CATCH;      
     END;

GO

