CREATE PROCEDURE[Usp_SC_SupportProvider_AddMembers]               
-- =============================================                  
-- Author  : Vishakha Thorave                 
-- Create date : 23-Apr-2024                  
-- Description : Add Members in the team                 
-- Command      : EXEC Usp_SC_SupportProvider_AddMembers                
                
-- =============================================                  
     
@SupportProviderID INT = 0,    
@CreatedBy INT = 0,                
@DtMember TT_SC_SupportProviderMembers READONLY                                    
AS                
 BEGIN                  
  BEGIN TRY                  
  SET NOCOUNT ON;                   
  DECLARE @CountryID INT=0 ,@ZIPCodeID INT=0;                  
                
  DECLARE @Min INT= 1, @Max INT= 0 ,@Insertedrows Int = 0,@StatusID Int = 0,@InsertedIdsString VARCHAR(255) = null;                
  SELECT @Max=COUNT(1) FROM @DtMember                  
  IF @CountryID = 0                  
  BEGIN                  
   SET @CountryID = 1;                  
  END;             
            
  Set @StatusID = (select KeyValue from AppConfig where Keytext ='TalentArbor.ApprovalStatus.AwaitingApproval')          
                      
  WHILE @Min <= @Max                  
   BEGIN                    
   DECLARE @FirstName VARCHAR(100)= NULL                  
     ,@LastName VARCHAR(100)= NULL                  
     ,@Email VARCHAR(255)= NULL                  
     ,@RoleID INT = 0                  
     ,@IsPrimaryContact BIT=0                  
     ,@JobTitle VARCHAR(100)= NULL                  
     ,@PhoneNumber VARCHAR(14)= NULL                 
     ,@ID INT = 0                
                    
   SELECT @FirstName = FirstName,                  
     @LastName = LastName,                  
     @Email = Email,                                                      
     @RoleID = RoleID,                
     @JobTitle = JobTitle,                
     @PhoneNumber = PhoneNumber,                
     @IsPrimaryContact = IsPrimaryContact                
     FROM @DtMember                  
     WHERE SrNo = @Min;                  
                              
   DECLARE @JobTitleID INT                  
   EXEC Usp_SC_IU_JobTitleMaster                   
     @JobTitleID = @JobTitleID OUTPUT,                   
     @JobTitleText = @JobTitle                  
                   
   DECLARE @IsActive BIT=0,                  
     @IsRemote BIT=0,                  
     @IsCallScriptEnabled BIT = 0,                  
     @IsEligibleForIncentive BIT= 0,                  
     @IsTwoStepEnable BIT=0,                
     @ClientHiringManagerID INT=0,                
     @LocationID INT= 1 -- 1-USA                 
                
   INSERT INTO [dbo].UserMaster(                  
   UserEmail         
   ,WorkPhone        
   ,LocationID                  
   ,RoleID                  
   ,IsActive                  
   ,IsRemote                  
   ,DisplayUserName                               
   ,CompanyID                  
   ,IsCallScriptEnabled                               
   ,CreatedDate                                            
   ,IsTwoStepEnable                  
   ,JobTitleID                  
   ,CountryID  
   ,SupportProviderID,Password)                  
     VALUES(                  
   @Email,         
   @PhoneNumber,        
   @LocationID,--fix value                  
   @RoleID,--fix value                  
   @IsActive,--fix value                  
   @IsRemote,--fix value                  
   Concat(@FirstName+' ',+@LastName),                
   1,                                 
   @IsCallScriptEnabled,--fix value                                
   GETDATE(),                                
   @IsTwoStepEnable,--fix value                  
   @JobTitleID,                  
   @CountryID,  
   @SupportProviderID,'');                 
                    
   SET @ID = IDENT_CURRENT('UserMaster');       
         
   IF(@InsertedIdsString IS NULL)      
 BEGIN      
  set @InsertedIdsString = @ID;      
 END      
 ELSE      
 BEGIN      
  set @InsertedIdsString = CONCAT(@InsertedIdsString,  ','+ CONVERT(varchar(10), @ID))      
 END      
      
   SET @Insertedrows  = @Insertedrows + @@rowcount;              
      
   IF(@IsPrimaryContact = 1)                
    BEGIN                
     INSERT INTO [dbo].SupportProviderContactTxn                
      (SupportProviderID,                
      ContactPersonName,                
      OfficeNumber,             
      Title,                
      Email,                
      CreatedBy,                
      CreatedDate,                
      IsActive,                
      UserID)                
     Values                
      (@SupportProviderID    ,         
      Concat(@FirstName+' ',+@LastName),                
      @PhoneNumber,                
      @JobTitle,                
      @Email,                
      @CreatedBy,                
      GetDate(),                
      1,                
      @ID)                
   SET @Insertedrows  = @Insertedrows + @@rowcount;              
    END             
          
   IF NOT EXISTS(SELECT 1 FROM  UserApprovalTxn WITH(NOLOCK) WHERE UserID=@ID)              
   BEGIN              
    INSERT INTO UserApprovalTxn(UserID,StatusID,LastReminderDate)              
    VALUES(@ID,@StatusID,GETDATE())              
     SET @Insertedrows  = @Insertedrows + @@rowcount;              
   END           
          
   SET @Min = @Min +1;            
       END          
          
    select @InsertedIdsString;      
            
    --select @Insertedrows;              
                                                    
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

