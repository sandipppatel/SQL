CREATE PROCEDURE[Usp_SC_U_ManageMemberProfile]      
-- =============================================        
-- Author  :vishakha thorave        
-- Create date :02/24/2022        
-- Description :Insert Multiple Member for Scource Connect Manage your Team Page        
-- Revised Date:        
--  Name : Haresh Kyada        
-- Date : 04/29/2020        
-- DESC : to Update the user master role and mapping into community user transaction for the new created user        
        
-- =============================================        
@ClientID  INT=0,        
@ClientMemberTypeId INT= 0,        
@UserID INT= 0,        
@FirstName VARCHAR(100) = NULL,         
@LastName VARCHAR(100) = NULL,        
@Email VARCHAR(100) = NULL,        
@SelectedRoles     VARCHAR(1000) = NULL,        
@HiringManagerMasterID  INT= 0,        
@CommunityMemberID INT= 0,        
@OldEmail VARCHAR(100) = NULL,        
@NewUser INT =0,        
@Url VARCHAR(100) = NULL,        
@JobTitle VARCHAR(100) = NULL,        
@EncCommunityMemberID VARCHAR(100) = NULL        
        
        
AS        
     BEGIN        
         SET NOCOUNT ON;        
         BEGIN TRY        
           
  DECLARE @NewUserID INT=0        
  DECLARE @CompanyID INT=1        
  DECLARE @PWd VARCHAR(100)=NULL;        
  DECLARE @ClientHiringManagerID INT = 0;         
  DECLARE @Name VARCHAR(100)=NULL;        
  DECLARE @SAClientHiringManagerID INT=0        
  SELECT @Name=CONCAT(@FirstName,' ',@LastName)            
      
  SELECT @PWd=NULL        
           
  DECLARE @RoleCompanyAdmin Int = (Select KeyValue From AppConfig where KeyText = 'CommunityRole.CompanyAdmin')        
  DECLARE @RoleHiringManager Int = (Select KeyValue From AppConfig where KeyText = 'CommunityRole.HiringManager')        
  DECLARE @RoleTeamManager Int = (Select KeyValue From AppConfig where KeyText = 'CommunityRole.TeamManager')        
  DECLARE @RoleAccountManager Int = (Select KeyValue From AppConfig where KeyText = 'CommunityRole.AccountManager')
  DECLARE @RoleMember Int = (Select KeyValue From AppConfig where KeyText = 'CommunityRole.Member')
  DECLARE @EmployerRoleGlobalProgramManager Int  = (Select KeyValue From AppConfig where KeyText = 'EmployerRole.GlobalProgramManager')                   
  DECLARE @EmployerRoleAccountManager Int = (Select KeyValue From AppConfig where KeyText = 'EmployerRole.AccountManager')                       
  DECLARE @EmployerRoleHiringManager Int  = (Select KeyValue From AppConfig where KeyText = 'EmployerRole.HiringManager')      
        
  DECLARE @CommunityTypeID INT=2 -- 2=Employeer and 1=Admin        
  ,@CommunityRoleID INT= @RoleCompanyAdmin -- 1=Admin         
  ,@ClientAccountTypeID INT= 1           
  ,@ClientTypeID INT = 1 -- 1=organization, 2=university        
           
  DECLARE @CompanyUserTypeID INT = 0        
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
  ,@RoleID INT=0        
  --set email body        
      
  DECLARE @EmailBody VARCHAR(MAX)=NULL        
           
  SELECT @EmailBody = Body FROM [TenantTemplateTxn] WITH(NOLOCK) WHERE Title='Join Team Invitation'        
        
  DECLARE @tblRole AS TABLE        
  (ID INT IDENTITY(1, 1),        
  tempRole INT);        
        
  INSERT INTO @tblRole(tempRole)        
  SELECT [Value] FROM String_Split(@SelectedRoles, ',');        
        
  BEGIN TRANSACTION;        
   DELETE FROM [dbo].[CommunityMemberRoleTxn]         
   WHERE  CommunityRoleID not in (select tempRole from @tblRole)         
   AND CommunityMemberID = @CommunityMemberID        
   AND CommunityRoleID <> @RoleMember;        
  COMMIT TRANSACTION;        
           
  IF @ClientID > 0        
  BEGIN        
  DECLARE @ClientName VARCHAR(100)=NULL        
            
  SELECT @CommunityClientID=CommunityClientID,      
      @ClientName=CM.ClientName       
  FROM CommunityClient CC WITH(NOLOCK)       
  INNER JOIN ClientMaster CM WITH(NOLOCK)       
   ON CM.ClientID=CC.ClientID       
   WHERE CC.ClientID = @ClientID;        
          
      
  IF NOT EXISTS (SELECT 1 FROM @tblRole WHERE tempRole IN (@RoleCompanyAdmin,@RoleHiringManager,@RoleTeamManager,@RoleAccountManager))       
  BEGIN        
   UPDATE UserMAster SET IsActive=0 WHERE  UserEmail=@OldEmail         
   UPDATE ClientHiringManagerMaster SET IsActive=0 WHERE  Email = @OldEmail          
  END             
  ELSE        
  BEGIN        
   UPDATE UserMAster SET IsActive=1 WHERE  UserEmail=@OldEmail         
   UPDATE ClientHiringManagerMaster SET IsActive=1 WHERE  Email = @OldEmail                
  END        
      
  DECLARE @UID INT=0               
  SELECT @UID=UserID FROM UserMaster WITH(NOLOCK) WHERE UserEmail= @OldEmail       
        
  DECLARE @UserRoleID int = 0;      
              
  --Delete from Manage Role for user      
  IF NOT EXISTS (SELECT 1 FROM @tblRole WHERE tempRole IN (@RoleHiringManager,@RoleTeamManager))                
  BEGIN        
   DELETE FROM ManageUserRoleTxn WHERE UserID=@UID AND RoleID=@EmployerRoleHiringManager        
  END     
  ELSE    
  BEGIN        
     SET  @UserRoleID = @EmployerRoleHiringManager    
  END    
  IF NOT EXISTS (SELECT 1 FROM @tblRole WHERE tempRole IN (@RoleCompanyAdmin))        
  BEGIN        
   DELETE FROM ManageUserRoleTxn WHERE UserID=@UID AND RoleID=@EmployerRoleGlobalProgramManager        
  END     
   ELSE    
  BEGIN        
     SET  @UserRoleID = @EmployerRoleGlobalProgramManager    
  END    
  IF NOT EXISTS (SELECT 1 FROM @tblRole WHERE tempRole IN (@RoleAccountManager))--Account Manager --CommunityRoleMAster        
  BEGIN        
   DELETE FROM ManageUserRoleTxn WHERE UserID=@UID AND RoleID=@EmployerRoleAccountManager        
  END    
  BEGIN        
     SET  @UserRoleID = @EmployerRoleGlobalProgramManager    
  END    
        
  IF EXISTS (SELECT 1 FROM @tblRole WHERE tempRole IN (@RoleCompanyAdmin,@RoleHiringManager,@RoleTeamManager,@RoleAccountManager))        
   BEGIN       
    DECLARE @JobTitleID INT = NULL;    
    
        
     IF @JobTitle IS NOT NULL AND @JobTitle <> ''        
     BEGIN        
      EXEC Usp_SC_IU_JobTitleMaster        
      @JobTitleID OUTPUT,        
      @JobTitle;        
     END;      
      
    IF EXISTS (SELECT 1 FROM UserMaster UM WITH (NOLOCK) WHERE UserEmail= @Email)        
     BEGIN                   
      UPDATE [dbo].UserMaster        
      SET       
       UserEmail = @Email,        
       JobTitleID =@JobTitleID,        
       DisplayUserName = CONCAT(@FirstName,' ',@LastName)        
      WHERE UserEmail= @Email        
     END        
   ELSE        
     BEGIN              
      IF NOT EXISTS( SELECT 1 FROM UserMAster WITH (NOLOCK) WHERE  UserEmail= @Email)                     
      BEGIN         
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
        ,JobTitleID)        
 
      VALUES(        
        @Email,        
        @Pwd,        
        @LocationID,--fix value        
        @UserRoleID,--role Master        
        @IsActive,--fix value        
        @IsRemote,--fix value        
        CONCAT(@FirstName,' ',@LastName),        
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
        @JobTitleID);                   
       SET @NewUserID  = IDENT_CURRENT('UserMaster');        
       SET @NewUser = 1;      
       SET @UID = @NewUserID      
       IF(@NewUserID >0)        
       BEGIN               
        IF NOT EXISTS(SELECT 1 FROM UserActiveTo WITH (NOLOCK) WHERE UserID = @NewUserID AND @IsActive = 0)        
        BEGIN        
         INSERT INTO UserActiveTo(        
         UserActiveToDate        
         ,UserID        
         ,CompanyID        
         )        
         VALUES(        
         GETDATE()        
         ,@NewUserID        
         ,@CompanyID        
         )        
        END        
       END        
      END        
     END      
               
   IF EXISTS (SELECT 1 FROM @tblRole WHERE tempRole IN (@RoleHiringManager,@RoleTeamManager))        
   BEGIN         
    
    SET @UserRoleID = @EmployerRoleHiringManager      
    IF(@UID>0)        
    BEGIN        
    EXEC Usp_SC_IU_ManageUserRoleTxn @UID,@UserRoleID,@ClientID,@CompanyID        
    END        
        
    IF NOT EXISTS (SELECT 1 FROM ClientHiringManagerMaster WITH (NOLOCK) WHERE  Email = @OldEmail)        
    BEGIN        
     INSERT INTO ClientHiringManagerMaster(        
      ClientHiringManagerName        
      ,ClientID        
      ,Email        
      ,Phone        
      ,CreatedDate        
      ,CreatedBy        
      ,CompanyID      
      ,Title)        
     VALUES(        
      Concat(@FirstName,' ',@LastName)        
      ,@ClientID        
      ,@Email        
      ,NULL        
      ,GETDATE()        
      ,@UserID        
      ,@CompanyID      
      ,'Manager')        
        
      SET @SAClientHiringManagerID= IDENT_CURRENT('ClientHiringManagerMaster');        
    END        
    ELSE        
    BEGIN        
     UPDATE ClientHiringManagerMaster        
     SET        
      ClientHiringManagerName = Concat(@FirstName,' ',@LastName),        
      Email = @Email        
     WHERE Email = @OldEmail;        
        
     SELECT @SAClientHiringManagerID=ClientHiringManagerID FROM ClientHiringManagerMaster WITH (NOLOCK) WHERE  Email=@Email         
    END     
     
 IF NOT EXISTS( SELECT 1 FROM ClientUserTxn WITH (NOLOCK) WHERE ClientID = @ClientID AND UserID = @UID )        
  BEGIN        
   INSERT INTO ClientUserTxn        
    (ClientID        
    ,UserID        
    ,ClientHiringManagerID)        
   VALUES(        
    @ClientID        
    ,@UID        
    ,@SAClientHiringManagerID)                         
  END        
           
   END        
      
   IF EXISTS (SELECT 1 FROM @tblRole WHERE tempRole IN (@RoleCompanyAdmin))        
   BEGIN        
    SET @UserRoleID=@EmployerRoleGlobalProgramManager --role mastre ->Global Program Manager        
    --Manage user transcation to identify client        
    IF(@UID>0)        
    BEGIN        
    EXEC Usp_SC_IU_ManageUserRoleTxn @UID,@UserRoleID,@ClientID,@CompanyID        
    END        
   END        
               
   IF EXISTS (SELECT 1 FROM @tblRole WHERE tempRole IN (@RoleAccountManager))--Account Manager --CommunityRoleMAster        
   BEGIN        
    SET @UserRoleID=@EmployerRoleAccountManager      
    IF(@UID>0)        
    BEGIN        
    EXEC Usp_SC_IU_ManageUserRoleTxn @UID,@UserRoleID,@ClientID,@CompanyID        
    END        
   END        
      
   If EXISTS(select 1 from @tblRole where tempRole = @RoleCompanyAdmin)        
   BEGIN        
    SET @CommunityTypeID = 1        
   END        
        
   IF EXISTS( SELECT 1 FROM CommunityMemberMaster WITH (NOLOCK) WHERE CommunityMemberID = @CommunityMemberID)        
     BEGIN        
      UPDATE [CommunityMemberMaster]        
      SET Email = @Email,        
      CommunityMemberTypeID =@CommunityTypeID        
      WHERE CommunityMemberID = @CommunityMemberID;        
        
      UPDATE CommunityMemberProfile        
      SET FirstName = @FirstName        
      ,LastName = @LastName        
      ,ModifiedDate = GETDATE()        
      
      WHERE CommunityMemberID = @CommunityMemberID;         
      IF @NewUser > 0        
      BEGIN        
       INSERT INTO UserCommunityMappingTxn(        
       CommunityMemberID        
       ,UserID)        
       VALUES(        
       @CommunityMemberID        
       ,@NewUserID)        
      END               
     END        
    END        
   ELSE        
    BEGIN        
     SELECT @NewUserID=UserID FROM UserMaster WITH(NOLOCK) WHERE UserEmail= @Email         
     --update user master        
     UPDATE [dbo].UserMaster        
     SET UserEmail = @Email        
     ,DisplayUserName = Concat(@FirstName,' ',@LastName)      
     WHERE UserID=@NewUserID        
               
     --update member profile        
     UPDATE [CommunityMemberMaster]        
     SET Email = @Email        
     WHERE CommunityMemberID = @CommunityMemberID;        
        
     --update member profile details        
     UPDATE CommunityMemberProfile        
     SET FirstName = @FirstName        
     ,LastName = @LastName        
     ,ModifiedDate = GETDATE()        
     WHERE CommunityMemberID = @CommunityMemberID;        
    END        
             
  INSERT INTO CommunityMemberRoleTxn(        
   [CommunityMemberID]        
   ,[CommunityRoleID]        
   ,[CreatedDate]        
   ,[Description]        
   ,IsApproved        
   ,CommunityClientID)        
  SELECT @CommunityMemberID,tempRole,GETDATE(),'',1,@CommunityClientID        
  FROM @tblRole         
  WHERE tempRole NOT IN (select CommunityRoleID from CommunityMemberRoleTxn WITH(NOLOCK)         
  WHERE CommunityMemberID =@CommunityMemberID)         
  AND  tempRole<> @RoleMember            
        
  IF(@NewUser = 1 AND @NewUserID >0 AND @CommunityMemberID>0 )                       
   BEGIN        
      DECLARE @EmailToCandidateID INT= 0;        
      DECLARE @EmailBodyReplace VARCHAR(MAX)=NULL        
      SET @EmailBodyReplace =@EmailBody        
                     
      SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#CommAdmin#',CONCAT(@FirstName,' ',@LastName))        
      SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#ClientName#',ISNULL(@ClientName,''))        
      SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#Email#', ISNULL(@Email,''));        
      SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#siteUrl#',ISNULL(@Url,''));        
      SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#communitymemberid#',ISNULL(@EncCommunityMemberID,''))         
                                                                                               
     INSERT INTO dbo.EmailToCandidate        
    (FromEmailID,        
    EmailTo,        
    EmailSubject,        
    EmailBody,        
    EmailSentDate,        
    EmailSentTypeID,        
    UserTypeID,        
    UserID        
    )        
     VALUES        
     (1, --        
     @Email,        
     'Invite for Manage Team',        
     @EmailBodyReplace,        
     GETDATE(),        
     1, -- community mail        
     2, -- candidate                   
     1        
     );       
 
     SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');        
     IF @EmailToCandidateID <> 0        
   BEGIN        
    EXEC usp_IU_Replica_EmailToCandidate @EmailToCandidateID;        
   END        
   SET @Newuser=0        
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

