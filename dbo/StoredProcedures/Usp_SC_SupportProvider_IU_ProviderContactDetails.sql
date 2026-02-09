      
      
CREATE PROCEDURE[dbo].[Usp_SC_SupportProvider_IU_ProviderContactDetails]            
-- =============================================                            
-- Author  : Ravisha Joshi                          
-- Create date : 07-Oct-2024                            
-- Description :Insert update Primary Contact details for a support provider      
/*----------------------------------------------------------------------------------------------------  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo.      UpdatedDate              UpdatedBy                  Description  
1.         27-Jun-2025            Ravisha                    Add IsActive parameter  
----------------------------------------------------------------------------------------------------  
*/               
@SupportProviderContactTxnID   INT          = 0,              
@AddressID      INT          = 0,              
@SupportProviderID      INT          = 0,              
@ContactPersonName    VARCHAR(50)  = NULL,              
@OfficeNumber     VARCHAR(15)  = NULL,              
@Fax       VARCHAR(15)  = NULL,              
@Address1      VARCHAR(200) = NULL,              
@ZIPCode      NVARCHAR(10)  = NULL,              
@PositionGroupMasterID   INT          = 0,              
@JobTitleText       VARCHAR(250) = NULL,              
@Email       VARCHAR(250) = NULL,              
@CreatedBy      INT          = 0,              
@ZIPCodeID      INT    = 0,              
@CountryID      INT    = 0,              
@CreatedOrModifiedID INT = 0,            
@RegistrationSource    VARCHAR(50)  = NULL,              
@Password      VARCHAR(50)  = NULL,              
@PasswordHashEncoded    NVARCHAR(2048) = NULL,              
@Salt       VARBINARY(32) = NULL    ,  
@IsActive BIT = 0  
AS              
BEGIN              
    BEGIN TRY              
        SET NOCOUNT ON;            
 -- BEGIN TRANSACTION;               
            
  DECLARE @RoleID VARCHAR(10) = NULL, @UserID INT = 0, @CityID INT = 0, @StateID INT = 0, @LocationID INT= 1 -- 1-USA;            
  DECLARE @IsRemote BIT = 0, @IsCallScriptEnabled BIT = 0, @IsTwoStepEnable BIT = 0;            
  --SELECT @ZIPCodeID = ZIPCodeID from ZipCodeMaster WITH(NOLOCK) WHERE ZIPCode = @ZIPCodeID;                             
        SELECT @CityID = CityID from ZipCodeMaster WITH(NOLOCK) WHERE ZIPCodeID = @ZIPCodeID        
  SELECT @StateID = StateID from CityMaster WITH(NOLOCK) WHERE CityID = @CityID        
            
  IF @CountryID = 0                             
        BEGIN                             
            SET @CountryID = 1;                             
        END;                
  DECLARE @JobTitleID INT                             
     EXEC Usp_SC_IU_JobTitleMaster                              
     @JobTitleID = @JobTitleID OUTPUT,                              
     @JobTitleText = @JobTitleText             
            
  IF (@SupportProviderID > 0 AND @SupportProviderContactTxnID = 0)             
  BEGIN           
                
 SET @RoleID =(SELECT KEYValue from dbo.appconfig WHERE KEYTEXT ='SupportProviderRole.Administrator')                         
                        
 IF (NOT EXISTS (SELECT 1 FROM UserMaster WITH(NOLOCK) WHERE UserEmail = @Email))            
 BEGIN          
  INSERT INTO [dbo].UserMaster(UserEmail    
 ,LocationID    
 ,RoleID    
 ,IsActive    
 ,IsRemote     
 ,DisplayUserName                                          
    ,IsCallScriptEnabled    
 ,CreatedDate    
 ,IsTwoStepEnable    
 ,JobTitleID    
 ,CompanyID    
 ,CountryID    
 ,SupportProviderID    
 ,WorkPhone    
 ,CityID    
 ,StateID    
 ,PAssword    
 ,Extension)                             
  VALUES( @Email,                                          
   @LocationID,--fix value                             
   @RoleID,--fix value                             
   @IsActive,--fix value                             
   @IsRemote,--fix value                             
   @ContactPersonName,                             
   @IsCallScriptEnabled,--fix value                    
   GETDATE(),                                           
   @IsTwoStepEnable,--fix value                             
   @JobTitleID,                           
   1,                       
   @CountryID,                   
   @SupportProviderID,      
   @OfficeNumber,      
   @CityID,      
   @StateID,'','');                             
  SET @UserID  = IDENT_CURRENT('UserMaster');           
          
    --insert in supportproviderusetxn        
      INSERT INTO [dbo].SupportProviderUserTxn (UserID,SupportProviderID,CreatedBy,CreatedDate)                         
       VALUES (@UserID, @SupportProviderID, @CreatedOrModifiedID, GETDATE());         
 END     
     
 SET @AddressID = (SELECT TOP 1 AddressID FROM SupportProviderContactTxn WHERE SupportProviderContactTxnID = @SupportProviderContactTxnID)            
  IF (@AddressID IS NULL OR @AddressID = 0 OR NOT EXISTS(SELECT 1 FROM AddressMaster WITH(NOLOCK) WHERE AddressID = @AddressID))            
  BEGIN            
    INSERT INTO AddressMaster(Address1, ZIPCodeID,CountryID, CityID)                  
    VALUES(@Address1, @ZIPCodeID, @CountryID, @CityID)                           
    SET @AddressID = IDENT_CURRENT('AddressMaster');                    
  END            
  ELSE            
  BEGIN            
    UPDATE AddressMaster SET  Address1=@Address1 ,ZIPCodeID=@ZIPCodeID                             
          ,CountryID=@CountryID ,CityID=@CityID WHERE AddressID = @AddressID               
  END;      
    
  INSERT INTO [dbo].[SupportProviderContactTxn]            
   ([SupportProviderID]            
   ,[ContactPersonName]            
   ,[OfficeNumber]            
   ,[Fax]            
   ,[PositionGroupMasterID]            
   ,[Title]            
   ,[Email]            
   ,[CreatedBy]            
   ,[CreatedDate]            
   ,[IsActive]            
   ,[UserID],AddressID)            
   VALUES            
   (@SupportProviderID            
   ,@ContactPersonName            
   ,@OfficeNumber            
   ,@Fax            
   ,@PositionGroupMasterID            
   ,@JobTitleText            
   ,@Email            
   ,@CreatedOrModifiedID            
   ,GETDATE()            
   ,@IsActive           
   ,@UserID,@AddressID)            
            
  SET @SupportProviderContactTxnID = IDENT_CURRENT('SupportProviderContactTxn')            
        
  END;            
  ELSE            
  BEGIN            
   UPDATE [dbo].[SupportProviderContactTxn]            
      SET [ContactPersonName] = @ContactPersonName            
      ,[OfficeNumber] = @OfficeNumber            
      ,[Fax] = @Fax            
    ,[PositionGroupMasterID] = @PositionGroupMasterID            
      ,[Title] = @JobTitleText            
      ,[Email] = @Email            
      ,[ModifiedBy] = @CreatedOrModifiedID            
      ,[ModifiedDate] = GETDATE()     
   ,IsActive = @IsActive  
   ,AddressID=@AddressID    
    WHERE SupportProviderID = @SupportProviderID AND SupportProviderContactTxnID = @SupportProviderContactTxnID;            
            
    SET @UserID = (SELECT TOP 1 UserID FROM SupportProviderContactTxn WITH(NOLOCK) WHERE SupportProviderContactTxnID = @SupportProviderContactTxnID);            
            
    UPDATE UserMaster            
    SET DisplayUserName = @ContactPersonName            
       ,JobTitleID = @JobTitleID      
    ,WorkPhone = @OfficeNumber      
    ,UserEmail = @Email       
 ,CityID = @CityID      
 ,StateID = @StateID   
 ,IsActive = @IsActive  
     WHERE UserID = @UserID;            
  END;            
            
            
          
  --COMMIT TRANSACTION;            
            
  SELECT @UserID;            
 END TRY              
    BEGIN CATCH              
        EXEC dbo.Usperrorhandling;              
    END CATCH;              
END;

GO

