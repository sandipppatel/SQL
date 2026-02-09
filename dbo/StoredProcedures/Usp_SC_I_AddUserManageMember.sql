CREATE PROCEDURE[Usp_SC_I_AddUserManageMember]   
-- =============================================    
-- Author  :vishakha thorave    
-- Create date :03/10/2022    
-- Description :Insert Multiple Member for Scource Connect Manage your Team Page    
-- Revise History :     
-- Updated by :Vishakha Thorave    
-- Updated date :04/29/2022    
-- Description :Updated the User Roles for Community members and updated script to insert the actual userid in     
--                UserCommunityMappingTxn    
-- exec Usp_SC_I_AddUserManageMember 0,'Raj','Test','raj@msp.com',3907,'4bK3JTirSSouTt5b+wyd3A==',1    
-- =============================================    
@UserID INT= 0,    
@FirstName VARCHAR(100) = NULL,     
@LastName VARCHAR(100) = NULL,    
@Email VARCHAR(100) = NULL,    
@CommunityMemberID INT= 0,    
@Password VARCHAR(100) = NULL,    
@ClientID INT= 0,    
@PasswordHashEncoded NVARCHAR(4000) = NULL,    
@Salt AS VARBINARY(32) = NULL    
AS    
     BEGIN    
         SET NOCOUNT ON;    
         BEGIN TRY    
   DECLARE    
   @CompanyUserTypeID INT = 0    
   ,@CommunityClientID INT=0    
   --,@CommunityMemberID INT=0     
   ,@TenantMasterID INT=11 -- 11=SourceConnect -- check this value based on database into staging,producation with tenantmaster table    
   ,@CityID INT=0    
   ,@StateID INT=0       
   ,@IsActive BIT=1    
   ,@IsRemote BIT=0    
   ,@IsCallScriptEnabled BIT = 0    
   ,@IsEligibleForIncentive BIT= 0    
   ,@IsTwoStepEnable BIT=0    
   ,@LocationID INT= 1     
   ,@CompanyID INT=1    
   ,@RandomNumber INT=0     
   ,@Name VARCHAR(100)=NULL    
    
   Select @Name =Concat(@FirstName,' ',@LastName)    
        
   SELECT @RandomNumber = CAST(RAND()*1000000 AS INT) ;  
   
    DECLARE @EmployerRoleMember Int  = (Select KeyValue From AppConfig where KeyText = 'EmployerRole.Member')
    
           IF NOT EXISTS(SELECT 1 FROM UserMaster WITH (NOLOCK) where UserEmail=@Email)    
              BEGIN     
			  UPDATE CommunityMemberMaster SET PasswordHashEncoded=@PasswordHashEncoded    
			  ,Salt=@Salt WHERE Email=@Email    
                 
			   INSERT INTO [dbo].UserMaster(    
			   UserEmail    
			   ,Password    
			   ,LocationID    
			   ,RoleID    
			   ,IsActive    
			   ,IsRemote    
			   ,DisplayUserName    
			   ,WorkPhone    
			   ,Extension    
			   ,CompanyID    
			   ,IsCallScriptEnabled    
			   ,CellPhone    
			   ,CityID    
			   ,StateID    
			   ,CreatedDate    
			   ,ModifiedDate    
			   ,LinkedInProfile    
			   ,PositionGroupMasterID    
			   ,IsTwoStepEnable    
			   ,JobTitleID    
			   ,PasswordHashEncoded    
			   ,Salt)    
			  VALUES(    
			   @Email,    
			   @Password,    
			   @LocationID,--fix value    
			   @EmployerRoleMember,--fix value    
			   @IsActive,--fix value    
			   @IsRemote,--fix value    
			   Concat(@FirstName,' ',@LastName),    
			   NULL,    
			   NULL,    
			   @CompanyID,--fix value    
			   @IsCallScriptEnabled,--fix value    
			   NULL,    
			   NULL,    
			   NULL,    
			   GETDATE(),    
			   NULL,    
			   NULL,    
			   NULL,    
			   @IsTwoStepEnable,--fix value    
			   NULL    
			   ,@PasswordHashEncoded    
			   ,@Salt                
			  );     
    
			 SET @UserID  = IDENT_CURRENT('UserMaster');   
       
			 IF(@UserID >0)    
			 BEGIN    
			  IF NOT EXISTS(SELECT  1 from UserApprovalTxn WITH(NOLOCK) WHERE UserID=@UserID)    
			 BEGIN    
				  insert into UserApprovalTxn(UserID,StatusID,ApprovedBy,ApprovedDate,LastReminderDate)    
				  select @UserID,2,1,getdate(),getdate()    
			 END    
    
			 IF NOT EXISTS( SELECT 1 FROM ClientUserTxn WITH (NOLOCK) WHERE ClientID = @ClientID AND UserID = @UserID)    
			  BEGIN    
				   INSERT INTO ClientUserTxn    
				   (ClientID    
				   ,UserID)    
				   VALUES(    
				   @ClientID    
				   ,@UserID) 
                    
			  END  
			  
			 IF NOT EXISTS(SELECT 1 FROM UserActiveTo WITH (NOLOCK) WHERE UserID = @UserID AND @IsActive = 0)    
			  BEGIN    
				   INSERT INTO UserActiveTo(    
				   UserActiveToDate    
				   ,UserID    
				   ,CompanyID)    
				   VALUES(    
				   GETDATE()    
				   ,@UserID    
				   ,@CompanyID)    
			  END    
                 
				 INSERT INTO UserCommunityMappingTxn(    
				 CommunityMemberID    
				 ,UserID)    
				 VALUES(    
				 @CommunityMemberID    
				 ,@UserID)    
			 END   
       
			 IF NOT EXISTS( SELECT 1 FROM CandidateAppVerification WITH (NOLOCK) WHERE VerificationEmail = @Email)    
			  BEGIN    
			   INSERT INTO CandidateAppVerification(    
			   EmailCode    
			   ,IsVerify    
			   ,VerificationDate    
			   ,EntryDate    
			   ,CompanyID    
			   ,VerificationEmail    
			   ,VerificationType    
			   )    
			   VALUES(    
			   @RandomNumber    
			   ,1    
			   ,GETDATE()    
			   ,GETDATE()    
			   ,1    
			   ,@Email    
			   ,2)    
			  END     
			 ELSE    
			  BEGIN    
			   UPDATE CandidateAppVerification SET IsVerify=1 WHERE VerificationEmail=@Email    
			  END    
    
              END    
           ELSE    
   BEGIN       
    DECLARE @UserIDu INT =0    
    
    select @UserIDu=UserID FROM usermaster with(nolock)  WHERE UserEmail=@Email    
            
    IF NOT EXISTS(SELECT  1 from UserApprovalTxn WITH(NOLOCK) WHERE UserID=@UserIDu)    
     BEGIN    
      insert into UserApprovalTxn(UserID,StatusID,ApprovedBy,ApprovedDate,LastReminderDate)    
      select @UserIDu,2,1,getdate(),getdate()    
     END    
  
    UPDATE CommunityMemberMaster   
     SET   
     PasswordHashEncoded=@PasswordHashEncoded    
     ,Salt=@Salt   
    WHERE Email=@Email    
    
    UPDATE UserMaster   
     SET   
     PasswordHashEncoded=@PasswordHashEncoded    
     ,Salt=@Salt   
    WHERE UserEmail=@Email    
  
    IF NOT EXISTS( SELECT 1 FROM CandidateAppVerification WITH (NOLOCK) WHERE VerificationEmail = @Email)    
     BEGIN    
      INSERT INTO CandidateAppVerification(    
      EmailCode    
      ,IsVerify    
      ,VerificationDate    
      ,EntryDate    
      ,CompanyID    
      ,VerificationEmail    
      ,VerificationType)    
      VALUES(    
      @RandomNumber    
      ,1    
      ,GETDATE()    
      ,GETDATE()    
      ,1    
      ,@Email    
      ,2)    
     END     
    ELSE    
     BEGIN    
      UPDATE CandidateAppVerification SET IsVerify=1 WHERE VerificationEmail=@Email    
     END    
          END    
     SELECT 1;    
         END TRY    
         BEGIN CATCH    
             SELECT 0;    
             IF @@TRANCOUNT > 0    
                 ROLLBACK TRANSACTION;    
             EXEC uspErrorHandling;    
         END CATCH;    
         SET NOCOUNT OFF;    
     END;

GO

