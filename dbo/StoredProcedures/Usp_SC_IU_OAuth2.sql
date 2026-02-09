-- =============================================    
-- Author:  Suchit Khunt    
-- Create date: 01-08-2022    
-- Description: Insert OAuth2 Data    
-- EXEC Usp_SC_IU_OAuth2    
/*    
HISTORY    
Date  Auther  Changes    
07-05-23 Suchit  CandidateID Added    
*/    
-- =============================================    
CREATE PROCEDURE[Usp_SC_IU_OAuth2]    
@OAuth2IdentityID AS INT,    
@UserID AS INT = NULL,    
@CandidateMasterID AS INT = NULL,    
@FirstName AS varchar(250),    
@LastName AS varchar(250),    
@Email AS varchar(250),    
@Provider AS varchar(250),    
@Picture AS nvarchar(MAX),    
@AuthIdentity AS nvarchar(MAX),    
@CreatedBy AS INT    
AS    
BEGIN    
SET NOCOUNT ON;    
 BEGIN TRY    
 -- BEGIN TRANSACTION;   


   INSERT INTO [dbo].[OAuth2Identity]    
          ([UserID]    
       ,[CandidateMasterID]    
          ,[FirstName]    
          ,[LastName]    
          ,[Email]    
          ,[Provider]    
          ,[Picture]    
          ,[AuthIdentity]    
          ,[CreatedBy]    
          ,[CreatedDate])    
    VALUES    
          (@UserID    
         ,@CandidateMasterID     
          ,@FirstName    
          ,@LastName    
          ,@Email    
          ,@Provider    
          ,@Picture    
          ,@AuthIdentity    
          ,@CreatedBy    
          ,GETUTCDATE())    
  --COMMIT TRANSACTION;    
    
 SET @OAuth2IdentityID = IDENT_CURRENT('OAuth2Identity');   

 SELECT @OAuth2IdentityID;  
 
 END TRY    
 BEGIN CATCH    
     --IF @@TRANCOUNT > 0    
     --    ROLLBACK TRANSACTION;    
     EXEC uspErrorHandling;    
 END CATCH;    
SET NOCOUNT OFF;    
END

GO

