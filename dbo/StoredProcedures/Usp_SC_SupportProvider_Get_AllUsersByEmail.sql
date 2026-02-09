
CREATE PROCEDURE[Usp_SC_SupportProvider_Get_AllUsersByEmail]  
  
-- =============================================  
-- Author  : Aravindhan  
-- Create date : 26-Apr-2024  
-- Description : Get User details   
-- EXEC command : EXEC [Usp_SC_SupportProvider_Get_AllUserByEmail] 'abc@email1.com'  
-- =============================================   
@UserEmail VARCHAR(150) = NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;               
   IF(@UserEmail IS NOT NULL)  
  BEGIN        
  SELECT UM.UserID AS UserID, UM.UserEmail AS UserEmail, UM.DisplayUserName AS DisplayUserName  
  FROM [dbo].[UserMaster] UM WITH (NOLOCK)  
  WHERE UM.UserEmail = @UserEmail;       
  END;    
  SET NOCOUNT OFF;  
 END TRY  
 BEGIN CATCH  
  EXEC dbo.uspErrorHandling;  
 END CATCH;  
END;

GO

