  
CREATE PROCEDURE [dbo].[Usp_SC_IU_SupportProviderMasterFromTSC]    
-- =============================================    
-- Author  : Sandip Patel    
-- Create date : 11-10-2017    
-- Description : Insert or update SupportProviderMaster for individual     
-- =============================================    
@SupportProviderID                     INT                               = 0,    
@SupportProviderCode                   VARCHAR(20)                       = NULL,    
@SupportProviderName                   VARCHAR(100)  = NULL,    
@IsActive                      BIT                               = 0,      
@CompanyWebsiteText            VARCHAR(255)                      = NULL,    
@UserID                        INT                               = 0,    
@UserEmail                     VARCHAR(255)                      = NULL,    
@Password                      VARCHAR(100)                      = NULL,   
@WorkPhone                     VARCHAR(25)                       = NULL,   
@DisplayUserName               VARCHAR(25)                       = NULL,   
@Address1                      VARCHAR(200)                      = NULL,    
@ZIPCode                       NVARCHAR(10)                       = NULL,    
@JobTitle                      VARCHAR(100)                      = NULL,   
@UserIDReturn                  INT OUTPUT,    
@ZIPCodeID                      INT        =0,    
@CountryID                      INT        =0,    
@RegistrationSource       VARCHAR(50)      = NULL,    
@PasswordHashEncoded       NVARCHAR(2048)     = NULL,    
@Salt          VARBINARY(32)     = NULL   
AS    
     BEGIN    
         BEGIN TRY    
             SET NOCOUNT ON;    
             BEGIN TRANSACTION;    
             DECLARE @ID INT, @UserIDRtn INT= 0;    
            
    IF @CountryID = 0    
                 BEGIN    
                     SET @CountryID = 1;    
                 END;    
     
             IF(@SupportProviderName IS NOT NULL    
                AND @SupportProviderName <> '')    
                 BEGIN    
                     IF(@SupportProviderID = 0    
                        OR NOT EXISTS    
                 (    
                           SELECT 1    
                           FROM SupportproviderMaster WITH (NOLOCK)    
                           WHERE SupportProviderID = @SupportProviderID    
                       ))    
                       AND EXISTS    
                     (    
                         SELECT 1    
          FROM SupportproviderMaster WITH (NOLOCK)    
                         WHERE SupportProviderName = @SupportProviderName    
                     )    
                         BEGIN    
                             SET @ID =    
                             (    
                                 SELECT TOP 1 SupportProviderID    
                                 FROM SupportproviderMaster WITH (NOLOCK)    
                                 WHERE UPPER(SupportProviderName) = UPPER(@SupportProviderName)    
                             );    
                             SET @SupportProviderID = @ID;    
                         END;    
                     ELSE    
                     IF(@SupportProviderID = 0    
                        OR NOT EXISTS    
                       (    
                           SELECT 1    
                           FROM SupportProviderMaster WITH (NOLOCK)    
                           WHERE SupportProviderID = @SupportProviderID    
                       ))    
                       AND NOT EXISTS    
                     (    
                         SELECT 1    
                         FROM SupportProviderMaster WITH (NOLOCK)    
                         WHERE SupportProviderName = @SupportProviderName    
                     )    
                         BEGIN    
                            EXEC Usp_SC_SupportProvider_I_RegisterProviderInfo  
       @DisplayUserName = @DisplayUserName,                       
       @UserEmail  = @UserEmail,                       
       @JobTitleText = @JobTitle,                   
       @SupportProviderName = @SupportProviderName,                       
       @OrganizationAddress = @Address1,                       
       @CountryID = @CountryID,                       
       @PostalCode = @ZipCode,              
       @ZIPCodeID  = @ZipCodeID,                
       @Phone = @WorkPhone,                       
       @CompanyWebsiteText = @CompanyWebsiteText  
    
                         END;    
                                         
                 END;    
             COMMIT TRANSACTION;    
                        
         END TRY    
         BEGIN CATCH    
             IF @@TRANCOUNT > 0    
                 BEGIN    
                     ROLLBACK TRANSACTION;    
                 END;    
             EXEC dbo.Usperrorhandling;    
         END CATCH;    
     END;

GO

