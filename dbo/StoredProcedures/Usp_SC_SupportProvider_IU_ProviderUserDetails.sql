CREATE PROCEDURE [dbo].[Usp_SC_SupportProvider_IU_ProviderUserDetails]                
-- =============================================                                  
-- Author  : Ravisha Joshi                                
-- Create date : 07-Oct-2024                                  
-- Description :Insert update user details for a support provider                            
/*----------------------------------------------------------------------------------------------------    
Update History :-    
----------------------------------------------------------------------------------------------------    
SrNo.      UpdatedDate              UpdatedBy                  Description    
1.         27-Jun-2025    Ravisha                    Add IsActive parameter    
2.         15-Oct-2025              Vishakha thorave           Added User State Transctions  
----------------------------------------------------------------------------------------------------    
*/                  
@SupportProviderUserTxnID   INT = 0,                  
@SupportProviderID      INT          = 0,                    
@DisplayUserName    VARCHAR(50)  = NULL,                    
@Phone     VARCHAR(15)  = NULL,                             
@JobTitleText       VARCHAR(250) = NULL,              
@Email       VARCHAR(250) = NULL,                   
@CountryID      INT    = 0,            
@CityID      INT    = 0,                    
@StateID      INT    = 0,            
@RoleID  INT = 0,        
@IsActive BIT = 0,    
@CreatedOrModifiedID INT = 0,                  
@RegistrationSource    VARCHAR(50)  = NULL,                    
@Password      VARCHAR(50)  = NULL,                    
@PasswordHashEncoded    NVARCHAR(2048) = NULL,                    
@Salt       VARBINARY(32) = NULL,  
@StateIDs VARCHAR(250) = NULL  
AS                    
BEGIN                    
    BEGIN TRY                    
        SET NOCOUNT ON;                  
                
                  
  DECLARE @UserID INT = 0, @LocationID INT= 1 -- 1-USA;                  
  DECLARE @IsRemote BIT = 0, @IsCallScriptEnabled BIT = 0, @IsTwoStepEnable BIT = 0;                
            
  IF @CountryID = 0                                   
        BEGIN                                   
            SET @CountryID = 1;                                   
        END;                      
  DECLARE @JobTitleID INT                                   
     EXEC Usp_SC_IU_JobTitleMaster                                    
     @JobTitleID = @JobTitleID OUTPUT,                                    
     @JobTitleText = @JobTitleText                   
                  
  IF (@SupportProviderID > 0 AND @SupportProviderUserTxnID = 0)                   
  BEGIN                 
           
   IF (@RoleID = 0 OR @RoleID IS NULL)          
   BEGIN          
   SET @RoleID =(SELECT KEYValue from dbo.appconfig WHERE KEYTEXT ='SupportProviderRole.User')              
   END                            
                              
   IF (NOT EXISTS (SELECT 1 FROM UserMaster WITH(NOLOCK) WHERE UserEmail = @Email))                  
   BEGIN                
    INSERT INTO [dbo].UserMaster(UserEmail,LocationID,RoleID,IsActive,IsRemote ,DisplayUserName ,WorkPhone          ,IsCallScriptEnabled,CreatedDate,IsTwoStepEnable,JobTitleID , CompanyID,CountryID,CityID,StateID,            
     RegistrationSource,SupportProviderID,Password,Extension)                                   
    VALUES( @Email,                                                
     @LocationID,--fix value                                   
     @RoleID,--fix value                                   
     @IsActive,--fix value                                   
     @IsRemote,--fix value                                   
     @DisplayUserName,              
     @Phone,            
     @IsCallScriptEnabled,--fix value                          
     GETDATE(),                                                 
     @IsTwoStepEnable,--fix value                                   
     @JobTitleID,     
     1,                             
     @CountryID,             
     @CityID,            
     @StateID,            
     @RegistrationSource,            
     @SupportProviderID      
  ,''      
  ,''      
  );                                   
    SET @UserID  = IDENT_CURRENT('UserMaster');   
   
 If(@StateIDs IS NOT NULL AND LTRIM(RTRIM(@StateIDs)) <> '')      
    BEGIN      
  DELETE FROM UserStateTxn WHERE UserId = @UserID       
         
  INSERT INTO UserStateTxn (StateId, UserId)      
     SELECT TRIM(value), @UserID      
     FROM STRING_SPLIT(@StateIDs, ',')      
     WHERE TRIM(value) <> '';      
  END    
                
   --insert in supportproviderusetxn              
     INSERT INTO [dbo].SupportProviderUserTxn (UserID,SupportProviderID,CreatedBy,CreatedDate)                               
      VALUES (@UserID, @SupportProviderID, @CreatedOrModifiedID, GETDATE());        
       
  -- EXEC Usp_SC_Map_SupportProvider_WithCandidate   @StateID  = @StateID,    
  --@UserID  = @UserID,    
  --@SupportProviderID  = @SupportProviderID    
   END          
 END        
  ELSE                  
  BEGIN                  
              
    SET @UserID = (SELECT TOP 1 UserID FROM SupportProviderUserTxn WITH(NOLOCK) WHERE SupportProviderUserTxnID = @SupportProviderUserTxnID);                  
            
  IF (@RoleID = 0 OR @RoleID IS NULL)          
 BEGIN          
 SET @RoleID =(SELECT KEYValue from dbo.appconfig WHERE KEYTEXT ='SupportProviderRole.User')              
 END                            
                      
        
    UPDATE UserMaster                  
    SET DisplayUserName = @DisplayUserName                  
  ,JobTitleID = @JobTitleID                 
  ,UserEmail = @Email         
  ,CityID = @CityID        
  ,StateID = @StateID        
  ,CountryID = @CountryID        
  ,WorkPhone = @Phone        
  ,RoleID = @RoleID        
  ,ModifiedDate = GETDATE()    
  ,IsActive = @IsActive    
     WHERE UserID = @UserID;     
    
 If(@StateIDs IS NOT NULL AND LTRIM(RTRIM(@StateIDs)) <> '')      
    BEGIN      
  DELETE FROM UserStateTxn WHERE UserId = @UserID       
         
  INSERT INTO UserStateTxn (StateId, UserId)      
     SELECT TRIM(value), @UserID      
     FROM STRING_SPLIT(@StateIDs, ',')      
     WHERE TRIM(value) <> '';      
  END    
          
 UPDATE SupportProviderUserTxn        
    SET ModifiedBy = @CreatedOrModifiedID        
    ,ModifiedDate = GETDATE()        
 WHERE SupportProviderUserTxnID = @SupportProviderUserTxnID        
  END;                  
              
            
                  
  SELECT @UserID;                  
 END TRY                    
    BEGIN CATCH                    
        EXEC dbo.Usperrorhandling;                    
    END CATCH;                    
END;

GO

