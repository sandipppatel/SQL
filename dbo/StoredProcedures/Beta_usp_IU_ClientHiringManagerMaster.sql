CREATE PROCEDURE [Beta_usp_IU_ClientHiringManagerMaster]        
-- =============================================        
-- Author: HARESH KYADA        
-- Create date : 09/12/2017        
-- Description : Insert or update ClientHiringManagerMaster for individual         
        
/*Parameters : Exec [Usp_IU_ClientHiringManagerMaster]         
        
 -- Updated By : Sweta Rana        
 -- Date : 18-10-2019        
 -- Added new Field LinkedInProfile    
     
   -- Update By : Aravindhan     
 -- Date : 25-08-2025     
 -- Included CountryID  
 
  -- Update By : CHAITALI SHINDE         
 -- Date : 11-10-2025         
 -- Included ADD CountryID IN ClientHiringManagerMaster TABLE 
*/        
        
-- =============================================        
@ClientHiringManagerID   INT          = 0,        
@ClientHiringManagerName VARCHAR(100) = NULL,        
@ClientID                INT          = 0,        
@DepartmentID            INT          = NULL,        
@Title                   VARCHAR(100) = '',        
@Email                   VARCHAR(255) = NULL,        
@Phone                   VARCHAR(15)  = NULL,        
@Fax                     VARCHAR(15)  = NULL,        
@Extension               VARCHAR(5)   = NULL,        
@CreatedOrModifiedBy     INT          = 0,        
@Location                VARCHAR(200) = NULL,        
@ZIPCode                 VARCHAR(20)  = NULL,        
@ZIPCodeID               INT          = NULL,        
@IsActive                BIT          = 0,        
@CompanyID               TINYINT      = NULL,        
@LinkedInProfile         VARCHAR(500) = NULL,        
@Password                VARCHAR(255) = NULL        
,@PasswordHashEncoded NVARCHAR(2048) = NULL        
,@Salt VARBINARY(32) = NULL        
,@CountryID INT =0    
AS        
     BEGIN        
         BEGIN TRY        
             SET NOCOUNT ON;        
        
             --DECLARE @ID INT        
             DECLARE @NewCreatedID INT, @OldEmail VARCHAR(255)= NULL;        
             IF @Phone IS NOT NULL        
                 BEGIN        
                     SET @Phone = REPLACE(@Phone, '-', '');        
                 END;        
             IF @Fax IS NOT NULL        
                 BEGIN        
                     SET @Fax = REPLACE(@Fax, '-', '');        
                 END;        
   DECLARE @OldUserID INT=0        
   DECLARE @NewUserID INT=0        
        
             IF(@ClientHiringManagerName <> ''        
                AND @ClientHiringManagerName IS NOT NULL        
                AND @ClientID <> 0        
                AND @ClientID IS NOT NULL        
                AND @Title IS NOT NULL)        
                 BEGIN        
                     IF(NOT EXISTS        
                       (        
                           SELECT 1        
                           FROM ClientHiringManagerMaster WITH (NOLOCK)        
                           WHERE ClientHiringManagerID = @ClientHiringManagerID        
                       ))        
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
                              [Password],        
         PasswordHashEncoded,        
         Salt,
		 CountryID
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
                              @Password,        
         @PasswordHashEncoded,       
         @Salt ,
		 @CountryID 
                             );        
                             SET @NewCreatedID = IDENT_CURRENT('ClientHiringManagerMaster');        
                         END;        
       ELSE        
                         BEGIN        
                             SET @OldEmail =        
                             (        
                                 SELECT email        
                                 FROM ClientHiringManagerMaster WITH (NOLOCK)        
                                 WHERE ClientHiringManagerID = @ClientHiringManagerID        
                             );        
        SET @OldUserID = ISNULL((SELECT UserID FROM UserMaster WITH (NOLOCK) WHERE UserEmail = @OldEmail AND RoleID = 40), 0);        
                                     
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
                                   [Password] = @Password,        
           PasswordHashEncoded = @PasswordHashEncoded,        
           Salt = @Salt,
		    CountryID=@CountryID
                             WHERE ClientHiringManagerID = @ClientHiringManagerID;        
                             SET @NewCreatedID = @ClientHiringManagerID;        
                         END;        
        
                     -- Insert or Update UserMaster for Hiring manager user        
                     DECLARE @StartDate DATE= NULL, @EndDate DATE= NULL, @UserID INT= 0, @FromID INT= 0;        
                     SET @StartDate = '2016-01-01';        
                     SET @EndDate = '2100-12-31';        
      IF @Email IS NULL        
      BEGIN        
       SET @Email=''        
      END         
     IF @PasswordHashEncoded IS NULL        
      BEGIN        
       SET @PasswordHashEncoded=''        
      END        
     IF @OldEmail IS NULL        
      BEGIN        
       SET @OldEmail=''        
      END        
             
     SET @NewUserID = ISNULL((SELECT UserID FROM UserMaster WITH (NOLOCK) WHERE UserEmail=@Email), 0);        
        
        
                     IF @IsActive = 0 OR LEN(@Email)=0        
                         BEGIN        
        SELECT @UserID=UserID FROM UserMaster WITH(NOLOCK) WHERE UserEmail = @OldEmail;        
                             UPDATE UserMaster        
        SET IsActive = 0        
                             WHERE UserID = @OldUserID;        
                
        UPDATE UserCompanyTxn SET IsActive=@IsActive WHERE UserID=@OldUserID        
               
       INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)        
       SELECT 'UserCompanyTxn','UPDATE',@OldUserID,@CreatedOrModifiedBy,GETDATE(),@CompanyID        
        
       UPDATE FromEmailMaster SET IsActive=@IsActive WHERE UserID=@OldUserID        
               
       INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)        
       SELECT 'FromEmailMaster','UPDATE',@OldUserID,@CreatedOrModifiedBy,GETDATE(),@CompanyID        
                         END;        
                     ELSE        
      BEGIN                 
       IF LEN(@Email)>0 AND LEN(@PasswordHashEncoded)>0 AND @NewUserID=0        
        BEGIN        
         INSERT INTO [dbo].UserMaster        
         (UserEmail,        
          Password,        
          LocationID,        
          RoleID,        
          IsActive,        
          IsRemote,        
          DisplayUserName,        
          WorkPhone,        
          Extension,        
          CompanyID,        
          IsCallScriptEnabled,        
          CellPhone,        
          LinkedInProfileUrl,        
          PasswordHashEncoded,        
          Salt        
         )        
         VALUES        
         (@Email,        
          @Password,        
          4, -- By Default USA Location For Emloyer        
          40, -- By Default Role For Emloyer        
          @IsActive,            1,        
          @ClientHiringManagerName,        
          @Phone,        
          @Extension,        
          @CompanyID,        
          0,        
          NULL,        
          NULL,        
          @PasswordHashEncoded,        
          @Salt        
         );        
         SET @UserID = IDENT_CURRENT('UserMaster');        
        
         INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)        
         VALUES('UserMaster','INSERT-'+CAST(@IsActive AS VARCHAR),@UserID,@CreatedOrModifiedBy,GETDATE(),@CompanyID)        
                 
         INSERT INTO [dbo].FromEmailMaster(Email,UserName,Password,CompanyServerID,IsActive,UserID,ClientAccountTypeID,CompanyID)        
         VALUES('staffing@rangam.com','spstaffing@rangam.com','5ggIG59jeP3LQjrxW+sIJFZ+4/Pm/jE2O40v0fSfsL6Ql2NAhYqjoLtnUucaAgsc',        
          2, -- CompanyServerID        
          1,--isactive        
          @UserID,        
          1,--client account        
          @CompanyID        
         );        
         SET @FromID = IDENT_CURRENT('FromEmailMaster');        
         INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)        
         VALUES('FromEmailMaster','INSERT',@UserID,@CreatedOrModifiedBy,GETDATE(),@CompanyID)        
                 
         INSERT INTO [dbo].UserCompanyTxn(UserID,ClientAccountTypeID,FromEmailID,IsActive,IsDefaultLogin,CompanyID)        
         VALUES(@UserID,1,@FromID,@IsActive,1,@CompanyID);        
                 
         INSERT INTO [dbo].UserActiveTo(UserActiveToDate,UserID,CompanyID)        
         VALUES(GETDATE(),@UserID,@CompanyID);        
        
         INSERT INTO [dbo].RemoteUserLogin(UserID,StartDate,EndDate,CompanyID)        
         VALUES(@UserID,@StartDate,@EndDate,@CompanyID);        
                 
         INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)        
         VALUES('RemoteUserLogin','INSERT-'+CAST(1 AS VARCHAR),@UserID,@CreatedOrModifiedBy,GETDATE(),@CompanyID)        
                 
         INSERT INTO [dbo].ClientUserTxn(ClientID,UserID,ClientHiringManagerID)        
         VALUES(@ClientID,@UserID,@NewCreatedID);        
        
         INSERT INTO [dbo].UserRoles(RoleID,UserID,CompanyID)        
         VALUES(40,@UserID,@CompanyID);        
        END                                        
                             ELSE        
        BEGIN        
         IF(@OldUserID>0 AND @NewUserID=0)        
          BEGIN          
           IF LEN(@PasswordHashEncoded)>0         
            BEGIN        
             UPDATE [dbo].UserMaster        
             SET        
              Password=@Password,        
 PasswordHashEncoded = @PasswordHashEncoded,        
              Salt = @Salt,        
              DisplayUserName = @ClientHiringManagerName,        
              WorkPhone = @Phone,        
              UserEmail = @Email        
             WHERE UserID = @OldUserID        
              AND RoleID = 40;        
            END        
           ELSE        
            BEGIN        
             UPDATE [dbo].UserMaster        
             SET        
              DisplayUserName = @ClientHiringManagerName,        
              WorkPhone = @Phone,        
              UserEmail = @Email        
             WHERE UserID = @OldUserID        
              AND RoleID = 40;        
            END        
           UPDATE UserCompanyTxn        
           SET IsActive = @IsActive         
           WHERE UserID = @OldUserID;        
                     
           INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)                                                             
           VALUES('UserCompanyTxn','UPDATE',@OldUserID,@CreatedOrModifiedBy,GETDATE(),@CompanyID);        
                     
           UPDATE FromEmailMaster        
            SET        
            IsActive = @IsActive        
           WHERE UserID = @OldUserID;        
                     
           INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)        
           VALUES('FromEmailMaster','UPDATE',@OldUserID,@CreatedOrModifiedBy,GETDATE(),@CompanyID);        
          END                    
         END                  
      END               
                                 
                     --hirirng manager address info        
                     IF(@NewCreatedID <> 0)        
                         BEGIN        
                             DECLARE @AddressID INT= 0;        
                             IF(@ZIPCodeID = 0)        
                                 BEGIN        
                                     SELECT TOP 1 @ZIPCodeID = ZIPCodeID        
                                     FROM ZIPCodeMaster WITH (NOLOCK)        
                                     WHERE ZIPCode = RTRIM(LTRIM(@ZIPCode));        
                                 END;        
                             --SET AddressID for Clients        
                             SELECT @AddressID = AddressID        
                             FROM ClientHiringManagerContactTxn WITH (NOLOCK)        
                             WHERE ClientHiringManagerID = @NewCreatedID;        
                             IF(@ZIPCodeID > 0)        
                                 BEGIN        
                                     IF NOT EXISTS        
                                     (        
                                         SELECT 1        
                                         FROM ClientHiringManagerContactTxn WITH (NOLOCK)        
                                         WHERE ClientHiringManagerID = @NewCreatedID        
                                     )        
                                         BEGIN        
                                             INSERT INTO [dbo].[AddressMaster]        
                                             (Address1,        
                                              Address2,        
                                              ZIPCodeID,        
                                              CompanyID,    
             CountryID    
                                             )        
                                             VALUES        
                                             (RTRIM(LTRIM(@Location)),        
                                              NULL,        
                                              @ZIPCodeID,        
                                              @CompanyID,    
             @CountryID    
                                             );        
                                             SET @AddressID = IDENT_CURRENT('AddressMaster');        
                                         IF @AddressID > 0        
                                                 BEGIN        
                                                     INSERT INTO ClientHiringManagerContactTxn        
                                                     (AddressID,        
                                                      ClientHiringManagerID,        
                                                      CompanyID    
                   
                                                     )        
                                                     VALUES        
                                                     (@AddressID,        
                                              @NewCreatedID,        
                                                      @CompanyID    
                   
                                                     );        
                                                 END;        
                                         END;        
                                     ELSE        
                                         BEGIN        
                                             UPDATE [dbo].[AddressMaster]        
                                               SET        
                                                   Address1 = RTRIM(LTRIM(@Location)),        
                                                   Address2 = NULL,        
                                                   ZIPCodeID = @ZIPCodeID,        
                                                   CompanyID = @CompanyID,    
               CountryID = @CountryID    
                                             WHERE AddressID = @AddressID;        
                                         END;        
                                 END;        
                             ELSE        
                                 BEGIN        
                                     DELETE FROM ClientHiringManagerContactTxn        
                                     WHERE ClientHiringManagerID = @NewCreatedID;        
                                     DELETE FROM AddressMaster        
                                     WHERE AddressID = @AddressID;        
                                 END;        
                         END;        
                 END;        
             SELECT @NewCreatedID;        
    ---========================================        
    --move hiring manager to HealthWorks        
    ---========================================        
--    IF(@NewCreatedID>0)        
--    BEGIN        
--     DECLARE @IsLinked BIT        
--      ,@LinkedServerName NVARCHAR(100)          
--      ,@DatabaseName NVARCHAR(100)        
--      ,@TalentChannelID INT = 0        
--      ,@query NVARCHAR(MAX)=''                
--      ,@SaltVar VARCHAR(500)        
--      ,@LinkID VARCHAR(36)        
--      ,@ClientLinkID VARCHAR(36)        
--      ,@Department VARCHAR(150)        
        
--     EXEC dbo.Usp_SC_LinkedServer_Existence          
--      @TalentChannelID = @TalentChannelID,        
--      @IsLinked = @IsLinked OUTPUT,          
--      @LinkedServerName = @LinkedServerName OUTPUT,          
--      @DatabaseName = @DatabaseName OUTPUT,          
--      @StoredProcedureName = 'Beta_usp_LinkedServer_IU_ClientHiringManagerMaster';        
            
--     IF(ISNULL(@IsLinked,0)=1)        
--      BEGIN        
        
--       SELECT @LinkID=LinkID,@SaltVar=master.dbo.fn_varbintohexstr(Salt)  FROM ClientHiringManagerMaster CMM WITH(NOLOCK) WHERE ClientHiringManagerID=@NewCreatedID        
--       SELECT @ClientLinkID=LinkID FROM ClientMaster CM WITH(NOLOCK) WHERE ClientID=@ClientID        
--       SELECT @Department=DepartmentName FROM DepartmentMaster CM WITH(NOLOCK) WHERE DepartmentID=@DepartmentID        
                      
--       IF(@LinkID IS NULL)        
--        BEGIN        
--         SET @LinkID=NEWID()        
--         UPDATE ClientHiringManagerMaster SET LinkID=@LinkID WHERE ClientHiringManagerID=@NewCreatedID        
--        END        
                
--       SET @query = '        
--       EXEC [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].Beta_usp_LinkedServer_IU_ClientHiringManagerMaster        
--        @LinkID = @LinkID,        
--        @ClientLinkID = @ClientLinkID,        
--        @ClientHiringManagerName = @ClientHiringManagerName,        
--        @Department = @Department,        
--        @Title = @Title,        
--        @Email = @Email,        
--        @Phone = @Phone,        
--        @Fax = @Fax,        
--        @Extension = @Extension,        
--        @Location = @Location,        
--        @ZIPCode = @ZIPCode,        
--        @ZIPCodeID = @ZIPCodeID,        
--        @IsActive = @IsActive,        
--        @LinkedInProfile = @LinkedInProfile,        
--        @Password = @Password,        
--        @PasswordHashEncoded = @PasswordHashEncoded,        
--        @SaltVar = @SaltVar'        
        
        
                
--       -- Print the dynamic SQL        
--       PRINT @query        
        
--       -- Execute the dynamic SQL        
--       EXEC sp_executesql @query, N'@LinkID VARCHAR(36),@ClientLinkID VARCHAR(36),@ClientHiringManagerName VARCHAR(100),@Department VARCHAR(150),@Title VARCHAR(100),@Email VARCHAR(255),@Phone VARCHAR(15),@Fax VARCHAR(15),@Extension VARCHAR(5),@LocationV
--A      
--RCHAR(200),@ZIPCode VARCHAR(20),@ZIPCodeID INT,@IsActive BIT,@LinkedInProfile VARCHAR(500),@Password  VARCHAR(255),@PasswordHashEncoded NVARCHAR(2048),@SaltVar VARCHAR(500)',        
--        @LinkID,@ClientLinkID,@ClientHiringManagerName ,@Department ,@Title ,@Email ,@Phone ,@Fax ,@Extension ,@Location ,@ZIPCode ,@ZIPCodeID ,@IsActive ,@LinkedInProfile ,@Password  ,@PasswordHashEncoded ,@SaltVar        
        
--      END        
--    END        
         END TRY        
         BEGIN CATCH        
             EXEC dbo.Usperrorhandling;        
         END CATCH;        
     END;

GO

