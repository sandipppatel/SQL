
  
CREATE PROCEDURE[Usp_SC_IU_ClientHiringManagerMaster]    
-- =============================================    
-- Author: HARESH KYADA    
-- Create date : 05/26/2022    
-- Description : Insert or update ClientHiringManagerMaster for individual     
-- =============================================    
@ClientHiringManagerID   INT          = 0,    
@ClientHiringManagerName VARCHAR(100) = NULL,    
@ClientID              INT          = 0,    
@DepartmentID            INT          = NULL,    
@Title                   VARCHAR(100) = '',    
@Email                   VARCHAR(255) = NULL,    
@Phone                   VARCHAR(15)  = NULL,    
@Fax                     VARCHAR(15)  = NULL,    
@Extension               VARCHAR(5)   = NULL,    
@Location                VARCHAR(200) = NULL,    
@ZIPCode                 VARCHAR(20)  = NULL,    
@ZIPCodeID               INT          = NULL,    
@IsActive                BIT          = 0,    
@LinkedInProfile         VARCHAR(500) = NULL,    
@Password                VARCHAR(255) = NULL,    
@PasswordHashEncoded NVARCHAR(4000) = NULL,    
@Salt AS VARBINARY(32) = NULL    
AS    
     BEGIN    
         BEGIN TRY    
             SET NOCOUNT ON;    
    
             DECLARE @NewCreatedID INT    
    DECLARE @OldUserID INT=0    
        
    DECLARE @CreatedOrModifiedBy INT=55  -- auto generated    
        
    DECLARE @CompanyID TINYINT=1 -- default 1    
    
             IF @Phone IS NOT NULL    
                 BEGIN    
                     SET @Phone = REPLACE(@Phone, '-', '');    
                 END;    
             IF @Fax IS NOT NULL    
                 BEGIN    
                     SET @Fax = REPLACE(@Fax, '-', '');    
                 END;    
       
   IF(@Title IS NULL)    
    BEGIN    
     SET @Title=''    
    END    
   --select clientid based on mapping client with SA     
   SELECT @ClientID=ClientID FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID    
       
       
       
            IF(@ClientHiringManagerName <> ''    
                AND @ClientHiringManagerName IS NOT NULL    
                AND @ClientID <> 0    
                AND @ClientID IS NOT NULL    
               )    
                 BEGIN    
         
                     IF NOT EXISTS ( SELECT 1 FROM ClientHiringManagerMaster WITH (NOLOCK) WHERE Email = @Email AND ClientID=@ClientID)    
                         BEGIN    
                             INSERT INTO [dbo].ClientHiringManagerMaster    
                             (ClientHiringManagerName,    
                              ClientID,    
                              DepartmentID,    
                              Title,    
                              Email,    
                              Phone,    
                              Fax,    
                              Extension,    
                              IsActive,    
                              CreatedBy,    
                              CreatedDate,    
                              CompanyID,    
                              LinkedInProfile,    
                              [Password]    
                             )    
                             VALUES    
                             (@ClientHiringManagerName,    
                              @ClientID,    
                              @DepartmentID,    
                              @Title,    
                              @Email,    
                              @Phone,    
                              @Fax,    
                              @Extension,    
                              @IsActive,    
                              @CreatedOrModifiedBy,    
                              GETDATE(),    
                              @CompanyID,    
                              @LinkedInProfile,    
                              @Password    
                             );    
                             SET @NewCreatedID = IDENT_CURRENT('ClientHiringManagerMaster');    
                         END;    
                     ELSE    
                         BEGIN    
                          SELECT  @ClientHiringManagerID= ClientHiringManagerID FROM ClientHiringManagerMaster WITH (NOLOCK) WHERE Email = @Email AND ClientID=@ClientID    
            
        UPDATE [dbo].ClientHiringManagerMaster    
        SET    
         ClientHiringManagerName = @ClientHiringManagerName,    
         ClientID = @ClientID,    
         DepartmentID = @DepartmentID,    
         Title = @Title,    
         Email = @Email,    
         Phone = @Phone,    
         Fax = @Fax,    
         Extension = @Extension,    
         IsActive = @IsActive,    
         ModifiedBy = @CreatedOrModifiedBy,    
         ModifiedDate = GETDATE(),    
         CompanyID = @CompanyID,    
         LinkedInProfile = @LinkedInProfile,    
         [Password] = @Password    
        WHERE ClientHiringManagerID = @ClientHiringManagerID;    
            
        SET @NewCreatedID = @ClientHiringManagerID;    
                         END;    
    
                     -- Insert or Update UserMaster for Hiring manager user    
     -- insert into errors(ErrorDateTime,ErrorMessage,ErrorDescription)    
  --  select getdate(),'call pass',@PasswordHashEncoded    
     EXEC Usp_SC_IU_UserMaster    
      @ClientHiringManagerName    
      ,@Email    
      ,@Password    
      ,@IsActive    
      ,@Phone    
      ,@Extension    
      ,@CompanyID    
      ,@PasswordHashEncoded    
      ,@Salt     
      ,@OldUserID OUTPUT    
     IF NOT EXISTS(select 1 FROM ClientUserTxn WITH(NOLOCK) WHERE ClientHiringManagerID=@NewCreatedID) AND @OldUserID>0    
      BEGIN    
       INSERT INTO [dbo].ClientUserTxn(ClientID,UserID,ClientHiringManagerID)    
       VALUES(@ClientID,@OldUserID,@NewCreatedID);    
      END    
    
                 END;    
           --  SELECT @NewCreatedID;    
         END TRY    
         BEGIN CATCH    
             EXEC dbo.Usperrorhandling;    
         END CATCH;    
     END;

GO

