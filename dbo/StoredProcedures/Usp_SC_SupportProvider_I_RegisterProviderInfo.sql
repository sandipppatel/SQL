  
CREATE PROCEDURE[dbo].[Usp_SC_SupportProvider_I_RegisterProviderInfo]                      
-- =============================================                         
-- Author  : Shilpa Kulkarni                        
-- Create date : 14-May-2024                         
-- Description : Register provider - Save contact and Organisation details                         
                   
-- =============================================                         
@DisplayUserName VARCHAR(25)  = NULL,                         
@UserEmail  VARCHAR(255)  = NULL,                         
@JobTitleText  VARCHAR(100) = NULL,                               
@SupportProviderName  VARCHAR(100) = NULL,                         
@OrganizationAddress VARCHAR(200) = NULL,                         
@CountryID   INT=0,                         
@PostalCode  NVARCHAR(10) = NULL,                
@ZIPCodeID    NVARCHAR(10)   = NULL,                  
@Phone  VARCHAR(15) = NULL,                         
@CompanyWebsiteText VARCHAR(255) = NULL,                         
@dtBusinessTypeTxn TT_SC_SUPPLIERREGISTRATIONTXNTABLESTYPE READONLY                                             
AS                         
   BEGIN                         
       BEGIN TRY                         
             SET NOCOUNT ON;                         
             BEGIN TRANSACTION;                         
             DECLARE @ID INT, @UserIDRtn INT= 0,@SupportProviderID INT = 0,@CityID INT = 0,@AddressID INT = 0;                           
              SELECT @ZIPCodeID = ZIPCodeID from ZipCodeMaster WITH(NOLOCK) WHERE ZIPCode = @PostalCode;                         
            SELECT @CityID = CityID from ZipCodeMaster WITH(NOLOCK) WHERE ZIPCodeID = @ZIPCodeID                        
                           
      IF @CountryID = 0                         
                 BEGIN                         
                     SET @CountryID = 1;                         
                 END;                         
                           
            IF(@SupportProviderName IS NOT NULL AND @SupportProviderName <> '')                                         
             BEGIN                         
      --if Name exists already in DB, dont make new entry :                         
      IF(@SupportProviderID = 0  OR NOT EXISTS(SELECT 1 FROM SupportProviderMaster WITH (NOLOCK) WHERE SupportProviderId = @SupportProviderID ))                                                                
      AND EXISTS(SELECT 1 FROM SupportProviderMaster WITH (NOLOCK)  WHERE SupportProviderName = @SupportProviderName)                                                     
      BEGIN                         
       SET @ID = (SELECT TOP 1 SupportProviderID FROM SupportProviderMaster WITH (NOLOCK)                     
       WHERE UPPER(SupportProviderName) = UPPER(@SupportProviderName));                                                      
       SET @SupportProviderID = @ID;                         
      END;                         
    ELSE                         
      -- if company name not exists, make a new entry                         
      IF(@SupportProviderID = 0   OR NOT EXISTS(SELECT 1 FROM SupportProviderMaster WITH (NOLOCK)                     
      WHERE SupportProviderID = @SupportProviderID )) AND NOT EXISTS(SELECT 1 FROM SupportProviderMaster                    
      WITH (NOLOCK)  WHERE SupportProviderName = @SupportProviderName )                                                                         
    BEGIN                         
      INSERT INTO [dbo].SupportProviderMaster                         
        (SupportProviderName, IsActive,IsVerify,JobTitle,CreatedDate )                         
        VALUES (RTRIM(LTRIM(@SupportProviderName)), 0,0,@JobTitleText, GETDATE());                         
      SET @ID = IDENT_CURRENT('SupportProviderMaster');                         
      SET @SupportProviderID = @ID;                        
     IF(@SupportProviderID <> 0 AND @SupportProviderID IS NOT NULL)                         
        BEGIN                       
        SET @AddressID = (Select TOP 1 AddressID from SupportProviderAddressTxn WHERE SupportProviderID = @SupportProviderID)                    
        IF NOT EXISTS(SELECT 1 FROM AddressMaster WITH(NOLOCK) WHERE AddressID = @AddressID)                             
         
        BEGIN               
         INSERT INTO AddressMaster(Address1, ZIPCodeID,CountryID, CityID)              
         VALUES(@OrganizationAddress, @ZIPCodeID, @CountryID, @CityID)                       
         SET @AddressID = IDENT_CURRENT('AddressMaster');    
     
    INSERT INTO [dbo].SupportProviderAddressTxn (AddressID,SupportProviderID,CreatedBy,CreatedDate)                         
    VALUES (@AddressID, @SupportProviderID, 1, GETDATE());      
       END                    
    ELSE                         
      BEGIN                         
      UPDATE AddressMaster SET  Address1=@OrganizationAddress ,ZIPCodeID=@ZIPCodeID                         
         ,CountryID=@CountryID ,CityID=@CityID WHERE AddressID = @AddressID                        
      SET @AddressID = IDENT_CURRENT('AddressMaster');                      
     END                         
                      
                        
     IF NOT EXISTS (SELECT 1 FROM SupportProviderBusinessTypeTxn WITH (NOLOCK) WHERE SupportProviderID = @SupportProviderID)                         
      BEGIN                         
        INSERT INTO [dbo].[SupportProviderBusinessTypeTxn]                         
         ([BusinessTypeID], [SupportProviderID],CreatedDate)                                                                            
         SELECT TxnTableID,@SupportProviderID,GETDATE() FROM @dtBusinessTypeTxn;                                                             
      END                         
    END;                         
                                              
                     --INSERT/UPDATE FOR TXNS TABLES                         
                     IF(@SupportProviderID <> 0)                         
                         BEGIN                                                          
                             IF(@CompanyWebsiteText <> ''  AND @CompanyWebsiteText IS NOT NULL)                                                        
        BEGIN                         
                                     IF NOT EXISTS (SELECT 1  FROM SupportProviderWebsite WITH (NOLOCK)  WHERE SupportProviderID = @SupportProviderID)                                                             
                                         BEGIN                         
                                             INSERT INTO [dbo].SupportProviderWebsite (WebsiteText,SupportProviderID)                                                                                                                                
                                             VALUES  (RTRIM(LTRIM(@CompanyWebsiteText)), @SupportProviderID );                                                                                                                 
                                         END;                         
                                     ELSE                         
                                         BEGIN                         
                                             UPDATE [dbo].SupportProviderWebsite                         
                                               SET WebsiteText = RTRIM(LTRIM(@CompanyWebsiteText))                         
                                             WHERE SupportProviderID = @SupportProviderID;                         
                                         END;                         
                                 END;                         
                         
                              
                                                              
       DECLARE @JobTitleID INT                         
       EXEC Usp_SC_IU_JobTitleMaster                         
       @JobTitleID = @JobTitleID OUTPUT,                          
       @JobTitleText = @JobTitleText                         
                         
       DECLARE @IsActive BIT=0, @IsRemote BIT=0,@IsCallScriptEnabled BIT = 0,                         
       @IsEligibleForIncentive BIT= 0,@IsTwoStepEnable BIT=0 ,@RoleID INT= 0,                         
          @ClientHiringManagerID INT=0 ,@LocationID INT= 1 -- 1-USA                       
                          
       SET @RoleID =(SELECT KEYValue from dbo.appconfig WHERE KEYTEXT ='SupportProviderRole.Administrator')                     
                      
           
        INSERT INTO [dbo].UserMaster(UserEmail,LocationID,RoleID,IsActive,IsRemote ,DisplayUserName                                      
          ,IsCallScriptEnabled,CreatedDate,IsTwoStepEnable,JobTitleID , CompanyID,CountryID,SupportProviderID,Password,WorkPhone)                         
          VALUES( @UserEmail,                                      
            @LocationID,--fix value                         
            @RoleID,--fix value                         
            1,--fix value                         
            @IsRemote,--fix value                         
            @DisplayUserName,                         
            @IsCallScriptEnabled,--fix value                
            GETDATE(),                                       
            @IsTwoStepEnable,--fix value                         
            @JobTitleID,                       
            1,                   
            @CountryID,               
            @SupportProviderID,'Test',@Phone);                         
          SET @UserIDRtn  = IDENT_CURRENT('UserMaster');                     
                             
             INSERT INTO [dbo].SupportProviderUserTxn (UserID,SupportProviderID,CreatedBy,CreatedDate)                         
       VALUES (@UserIDRtn, @SupportProviderID, 1, GETDATE());                    
                 
        IF(@UserIDRtn > 0)                 
        BEGIN                 
        Insert Into UserApprovalTxn(UserID,StatusID,ApprovedBy,ApprovedDate)                  
        Values(@UserIDRtn,2,@UserIDRtn,GetDate())                 
       END                 
       Update SupportProviderMaster  SET RCIUserID = @UserIDRtn  WHERE SupportProviderID = @SupportProviderID             
     INSERT INTO [dbo].SupportProviderContactTxn (AddressID,SupportProviderID,ContactPersonName,                   
       OfficeNumber,Email,CreatedBy,CreatedDate,IsActive,UserId)                         
       VALUES (@AddressID, @SupportProviderID,@DisplayUserName,  @Phone,@UserEmail, 1,  GETDATE(),1, @UserIDRtn);              
      END;                         
               END;                         
                          END                       
     COMMIT TRANSACTION;                         
      SELECT @UserIDRtn;                         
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

