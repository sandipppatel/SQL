      
  
  
  
CREATE PROCEDURE [dbo].[Usp_SC_U_CommunityMemberPassword]  
-- =============================================  
-- Author  : Vaibhavi Raval  
-- Create date : 19 Nov 2019  
-- Description : Update community member password  
-- Tables  : CommunityMemberMaster  
-- Parameters :EXEC Usp_SC_U_CommunityMemberPassword abc@email1.com,N'VS3IP8UHpKJxz0Yw4fVfAw=='    
-- =============================================   
@Email    VARCHAR(150) = NULL,  
@PasswordHashEncoded NVARCHAR(4000) = NULL,  
@Salt AS VARBINARY(32) = NULL  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
             DECLARE @ID INT= 0, @RID VARCHAR(100)= 0;  
             IF(@Email IS NOT NULL)  
                --AND @Password IS NOT NULL)  
                 BEGIN  
                     BEGIN TRANSACTION;   
                             IF EXISTS  
                             (  
                                 SELECT 1  
                                 FROM UserMaster WITH (NOLOCK)  
                                 WHERE UserEmail = @Email  
                             )  
                                 BEGIN  
                                     UPDATE [dbo].UserMaster  
                                         SET PasswordHashEncoded = @PasswordHashEncoded  
           ,Salt = @Salt  
                                     WHERE UserEmail = @Email;  
                                 END;   
                     UPDATE [dbo].CommunityMemberMaster  
       SET PasswordHashEncoded = @PasswordHashEncoded  
        ,Salt = @Salt  
                     WHERE Email = @Email;  
                     SELECT @ID = CommunityMemberID  
                     FROM [dbo].[CommunityMemberMaster] WITH (NOLOCK)  
                     WHERE Email = @Email;  
                     COMMIT TRANSACTION;  
                 END;  
             SELECT 1;  
             SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.uspErrorHandling;  
         END CATCH;  
     END;

GO

