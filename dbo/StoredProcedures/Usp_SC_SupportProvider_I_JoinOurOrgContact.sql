CREATE PROCEDURE[dbo].[Usp_SC_SupportProvider_I_JoinOurOrgContact]              
-- =============================================                
-- Author    : Shilpa Kulkarni                
-- Create date : 14-May-2024                
-- Description : Register provider - Save contact and Organisation details                
-- Command     : EXEC Usp_SC_SupportProvider_I_JoinOurOrgContact                
        
-- =============================================                
@DisplayUserName  VARCHAR(25) = NULL,                
@UserEmail        VARCHAR(255) = NULL,                
@JobTitleText     VARCHAR(100) = NULL,         
@SupportProviderName      VARCHAR(100)  = NULL,                
@CountryID        INT =0,                
@PostalCode       NVARCHAR(10)= NULL,                
@Phone            VARCHAR(15) = NULL         
AS                
   BEGIN             
 SET NOCOUNT ON;                
         BEGIN TRY                
   --BEGIN TRANSACTION;                
   DECLARE @ID INT, @UserIDRtn INT= 0,@SupportProviderID INT = 0, @ZIPCodeID INT=0;                
   IF @CountryID = 0                
    BEGIN                
    SET @CountryID = 1;                
    END;                
                    
   SELECT @SupportProviderID = SupportProviderID FROM SupportProviderMaster WITH(NOLOCK) WHERE SupportProviderName = @SupportProviderName                
        
   IF(@SupportProviderID <> 0)                
            BEGIN                   
    DECLARE @JobTitleID INT                
    EXEC Usp_SC_IU_JobTitleMaster                 
    @JobTitleID = @JobTitleID OUTPUT,                 
    @JobTitleText = @JobTitleText                
                
     DECLARE @IsActive BIT=0,  -- Active only after user is approved by Organization Admin              
     @IsRemote BIT=0, @IsCallScriptEnabled BIT = 0, @IsEligibleForIncentive BIT= 0,@RoleID INT= 0,               
     @IsTwoStepEnable BIT=0,@ClientHiringManagerID INT=0,@LocationID INT= 1 -- 1-USA                   
               
    SET @RoleID =(SELECT KEYValue from dbo.appconfig WHERE KEYTEXT ='SupportProviderRole.User')               
          
  IF NOT EXISTS(SELECT 1 FROM UserMaster WITH(NOLOCK) WHERE UserEmail = @UserEmail)  
	  BEGIN  
		   INSERT INTO [dbo].UserMaster(UserEmail,LocationID,RoleID,IsActive,IsRemote        
		  ,DisplayUserName,IsCallScriptEnabled,CreatedDate,IsTwoStepEnable,JobTitleID,CountryID,SupportProviderID,Password)        
		   VALUES(        
			 @UserEmail,        
			 @LocationID,--fix value        
			 @RoleID,--fix value        
			 @IsActive,--fix value        
			 @IsRemote,--fix value        
			 @DisplayUserName,        
				@IsCallScriptEnabled,--fix value         
			 GETDATE(),         
			 @IsTwoStepEnable,--fix value        
			 @JobTitleID,        
		   @CountryID,      
		@SupportProviderID,'');   
	 END  
       SET @UserIDRtn  = IDENT_CURRENT('UserMaster');                
   END;                
         SELECT 1;                    
         END TRY                
         BEGIN CATCH                
  IF @@TRANCOUNT > 0                
   BEGIN                
    ROLLBACK TRANSACTION;                
   END;                
  EXEC dbo.Usperrorhandling;                
    END CATCH;                
 SET NOCOUNT OFF;            
   END;

GO

