    
CREATE PROCEDURE[dbo].[Usp_SC_IU_ManageMember]                
-- =============================================                
-- Author  :Haresh Kyada                
-- Create date :02/16/2022                
-- Description :Insert Multiple Member for Scource Connect Manage your Team Page                
-- Revise History :                 
-- Updated by :Vishakha Thorave                
-- Updated date :04/29/2022                
-- Description :Updated the User Roles for Community members and updated script to insert the actual userid in                 
--                UserCommunityMappingTxn                
-- =============================================          
-- ClientHiringManagerMaster         
-- UserMaster         
-- ClientUserTxn        
-- UserActiveTo          
-- CommunityMemberMaster         
-- UserCommunityMappingTxn         
-- CommunityMemberProfile       
-- CommunityMemberActivation      
-- CommunityMemberRoleTxn      
-- CommunityMemberConfiguration         
-- EmailToCandidate       
        
--SP [Usp_SC_IU_ClientHiringManagerMaster]       
-- ClientHiringManagerMaster        
-- ClientUserTxn       
        
--SP [Usp_SC_IU_UserMaster]     
-- UserMaster        
-- UserCompanyTxn        
-- FromEmailMaster        
-- UserActiveTo      
-- RemoteUserLogin        
-- UserRoles       
      
-- Usp_SC_IU_ManageUserRoleTxn        
-- ManageUserRoleTxn       
        
-- usp_IU_Replica_EmailToCandidate        
-- Replica_EmailToCandidate        
-- Replica_EmailToCandidateTxn        
-- Replica_EmailToCandidateBCC        
-- Replica_EmailToCandidateAttachment        
        
@ClientID  INT=0,                
@ClientMemberTypeId INT= 0,                
@UserID INT= 0,                
@Url VARCHAR(100) = NULL,                
@EncCommunityMemberID VARCHAR(100) = NULL,                
@DtMembers TT_SC_MemberProfile READONLY                
AS                
 BEGIN                
  SET NOCOUNT ON;                
  BEGIN TRY                
           
  DECLARE @NewUserID INT=0;                
  DECLARE @CompanyID INT=1                
  DECLARE @PWd VARCHAR(100)=NULL;                
  DECLARE @SPClientHiringManagerID INT = 0;                 
  DECLARE @Name VARCHAR(100)=NULL;                
                  
  SELECT @PWd= ' ';                
                               
  DECLARE @CommunityTypeID INT=2 -- 2=Employeer and 1=Admin                
  ,@CommunityRoleID INT=1 -- 1=Admin                 
  ,@ClientAccountTypeID INT= 1                   
  ,@ClientTypeID INT = 1 -- 1=organization, 2=university                
                   
                  
  DECLARE @CompanyUserTypeID INT = 0                
  ,@CommunityClientID INT=0                
  ,@CommunityMemberID INT=0                 
  ,@TenantMasterID INT=11 -- 11=SourceConnect -- check this value based on database into staging,producation with tenantmaster table                
  ,@CityID INT=0                
  ,@StateID INT=0                   
  ,@IsActive BIT=1                
  ,@IsRemote BIT=0                
  ,@IsCallScriptEnabled BIT = 0                
  ,@IsEligibleForIncentive BIT= 0                
  ,@IsTwoStepEnable BIT=0                
  ,@LocationID INT= 1                
  ,@FirstEmailtoCandidateID  INT = 0                
  ,@ClientHiringManagerID INT=0         
          
  --set email body                
  DECLARE @EmailBody VARCHAR(MAX)=NULL                
  SELECT @EmailBody = Body from [TenantTemplateTxn] where Title='Join Team Invitation'  AND TenantMasterId=11 --SourceConnect Tenant ID                
                
  IF @ClientID > 0                
  BEGIN                
   DECLARE @Min INT= 1, @Max INT= 0, @rowCountforLoop INT= 1;                
   SELECT @Max=COUNT(1) FROM @DtMembers                
                    
   DECLARE @ClientName VARCHAR(100)=NULL                
   SELECT         
    @CommunityClientID=CommunityClientID,        
    @ClientName=CM.ClientName         
   FROM CommunityClient CC WITH(NOLOCK)                 
    INNER JOIN ClientMaster CM WITH(NOLOCK)                 
   ON CM.ClientID=CC.ClientID                
    WHERE CC.ClientID = @ClientID;                
                             
   WHILE @Min <= @Max                
   BEGIN                
   SET @CommunityMemberID=0                
           
   DECLARE @FirstName VARCHAR(100)= NULL                
   ,@LastName VARCHAR(100)= NULL                
   ,@Email VARCHAR(255)= NULL                
   ,@RoleID INT=0                
   ,@IsProfileExist BIT=0                
   ,@resetpasswordurl VARCHAR(1000)= NULL                
                  
   SELECT @FirstName = FirstName,                
   @LastName = LastName,                
   @Email = Email,                                               
   @RoleID = RoleID                
   FROM @DtMembers                
   WHERE SrNo = @Min;        
         
   DECLARE @RoleCompanyAdmin Int = (Select KeyValue From AppConfig where KeyText = 'CommunityRole.CompanyAdmin')      
   DECLARE @RoleHiringManager Int = (Select KeyValue From AppConfig where KeyText = 'CommunityRole.HiringManager')      
   DECLARE @RoleTeamManager Int = (Select KeyValue From AppConfig where KeyText = 'CommunityRole.TeamManager')      
   DECLARE @RoleAccountManager Int = (Select KeyValue From AppConfig where KeyText = 'CommunityRole.AccountManager')      
                
                
   SELECT @Name=CONCAT(@FirstName,' ',@LastName)                
                
   SET @CommunityTypeID = 2                
                
   If(@RoleID = 1)                
    BEGIN                
    SET @CommunityTypeID = 1                
    END                
                                            
   IF @RoleID IN (@RoleCompanyAdmin,@RoleHiringManager,@RoleTeamManager,@RoleAccountManager) --(3,9,1,11) -- 1-Company Admin,3-Hiring Manager,9-Team Manager,12-Account Manager                
   BEGIN                
   Declare @UserRoleID int = 0 ;                
   IF @RoleID = @RoleCompanyAdmin                 
    BEGIN                
     SET @UserRoleID = (Select KeyValue From AppConfig where KeyText = 'EmployerRole.GlobalProgramManager') --9 --for Role Master - Global Program Manager                
    END                
   ELSE IF @RoleID=@RoleAccountManager                
    BEGIN                
     SET @UserRoleID = (Select KeyValue From AppConfig where KeyText = 'EmployerRole.AccountManager')-- 25  --for Role Master - Account Manager(Employer)                
    END                
   ELSE                 
    BEGIN                
     SET @UserRoleID = (Select KeyValue From AppConfig where KeyText = 'EmployerRole.HiringManager')--13  --for Role Master - Hiring Manager                
    END                
           
   IF @RoleID IN(@RoleHiringManager,@RoleTeamManager ) -- if 3-Hiring Manager,9-Team Manager                
    BEGIN                                       
          IF NOT EXISTS (SELECT 1 FROM ClientHiringManagerMaster WITH (NOLOCK) WHERE Email = @Email AND ClientID = @ClientID)                
           BEGIN                
            INSERT INTO ClientHiringManagerMaster(                
             ClientHiringManagerName                
             ,ClientID                
             ,Email                
             ,Phone                
             ,CreatedDate                
             ,CreatedBy                
             ,CompanyID      
    ,Title      
             )                
            VALUES(                
              Concat(@FirstName,' ',@LastName)                
             ,@ClientID                
             ,@Email                
             ,NULL                
             ,GETDATE()                
             ,@UserID                
             ,@CompanyID,      
    'Manager')                
                
            SET @ClientHiringManagerID= IDENT_CURRENT('ClientHiringManagerMaster');                
           END                 
          ELSE                
           BEGIN                
            SELECT @ClientHiringManagerID=ClientHiringManagerID FROM ClientHiringManagerMaster WITH (NOLOCK) WHERE Email = @Email AND ClientID = @ClientID                
           END                        
         END                        
                
  IF NOT EXISTS (SELECT 1 FROM UserMaster UM WITH (NOLOCK) WHERE UserEmail = @Email)                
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
              @UserRoleID,--fix value                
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
            );                
               
            SET @NewUserID  = IDENT_CURRENT('UserMaster');                
                            
            --Manage user transcation to identify client                
            IF(@NewUserID>0)                
             BEGIN                
              EXEC Usp_SC_IU_ManageUserRoleTxn @NewUserID,@UserRoleID,@ClientID,@CompanyID                 
			       
             END                
            --IF(@CompanyUserTypeID = 2 AND @UserID >0)                
            IF(@NewUserID >0 AND @ClientHiringManagerID>0)                
             BEGIN                
              IF NOT EXISTS( SELECT 1 FROM ClientUserTxn WITH (NOLOCK) WHERE ClientID = @ClientID AND UserID = @NewUserID )                
               BEGIN                
                IF @ClientHiringManagerID=0                
                 BEGIN                
                  SET @ClientHiringManagerID=NULL                
                 END                
                               
                INSERT INTO ClientUserTxn                
                 (ClientID                
                 ,UserID                
                 ,ClientHiringManagerID                
                  )                
                 VALUES(                
                 @ClientID                
                 ,@NewUserID                
                 ,@ClientHiringManagerID                
                 )          
				 EXEC  usp_SC_IU_Employer_UserPermission  @ClientID=@ClientID     
               END                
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
                
       IF(@NewUserID=0)                
        BEGIN                           
         SELECT @NewUserID=UserID FROM UserMaster UM WITH (NOLOCK) WHERE UserEmail = @Email                
         --Manage user transcation to identify client                
       IF(@NewUserID>0)                
          BEGIN                
           EXEC Usp_SC_IU_ManageUserRoleTxn @NewUserID,@UserRoleID,@ClientID,@CompanyID                             
          END                
        END                
                
       IF NOT EXISTS( SELECT 1 FROM CommunityMemberMaster WITH (NOLOCK) WHERE Email = @Email)                                                  
        BEGIN                
                        
         INSERT INTO [CommunityMemberMaster](                
            [Email]                
            ,[Password]                
            ,[CommunityMemberTypeID]                
            ,[RegisteredDate]                
            ,[JSEmail]                
            ,[TenantMasterId]                
            ,[WantToAttendInterviewTraining]                
    ,[WantToIsAttendIUTraining]                
            )                
            VALUES                
             (@Email,                
              @PWD,                
              @CommunityTypeID,                
              GETDATE(),                
              NULL,                
              @TenantMasterID,                
              NULL,                
              NULL                
             );                
          SET @CommunityMemberID = IDENT_CURRENT('CommunityMemberMaster');                
                                   
                
          --SELECT @EncCommunityMemberID=  dbo.UrlEncode(dbo.udf_EncryDecry(CAST(@CommunityMemberID AS VARCHAR),1))                
         -- SELECT @EncCommunityMemberID=  dbo.AESEncrypt(CAST(@CommunityMemberID AS VARCHAR))                
              
   SELECT @EncCommunityMemberID=  CAST(@CommunityMemberID AS VARCHAR)               
                
          IF @CommunityMemberID > 0                
           BEGIN                
            INSERT INTO [dbo].[CommunityClientMemberTxn]                
               (                
               CommunityMemberID,                
               CommunityClientID                
               )                
               VALUES                
               (@CommunityMemberID,                
               @CommunityClientID                
               )                
                
            IF @NewUserID>0 and NOT EXISTS(select 1 from UserCommunityMappingTxn with (nolock) where UserID=@NewUserID)                
             BEGIN                
              INSERT INTO UserCommunityMappingTxn(                
               CommunityMemberID                
      ,UserID                
               )                
              VALUES(                
               @CommunityMemberID                
               ,@NewUserID                
               )                
             END                
                
            INSERT INTO CommunityMemberProfile(                
             CommunityMemberID                
             ,FirstName                
             ,LastName                
             ,CreatedDate                
             ,ModifiedDate                
             ,PhoneNo                
             )                
            VALUES(                
             @CommunityMemberID                
             ,@FirstName                
             ,@LastName                
             ,GETDATE()                
             ,NULL                
             ,NULL                
             );                
                
            INSERT INTO CommunityMemberActivation(                
             [CommunityMemberID]                
             ,[IsActive]                
             ,[ActivationDate]                
             ,[DeactivationDate]                
             ,[CommunityMemberRegistrationID]                
             )                
            VALUES(                
             @CommunityMemberID,                
             1,                
             GETDATE(),                
             NULL,                
             NULL                
             );                
          
             -- add member as participant                
            IF(@RoleID IS NOT NULL AND @RoleID>0 )                
             BEGIN                
              INSERT INTO CommunityMemberRoleTxn(                
               [CommunityMemberID]                
               ,[CommunityRoleID]                
               ,[CreatedDate]                
               ,[Description]                
               ,IsApproved                
               ,CommunityClientID                
               )                
               VALUES(                
               @CommunityMemberID                
               ,@RoleID --hiring manager                 
               ,GETDATE()                
               ,''                
               ,1                
               ,@CommunityClientID                
               ),                
               (                
               @CommunityMemberID                
               ,6 --ByDefault RoleId for Member                
               ,GETDATE()                
               ,''                
               ,1                
               ,@CommunityClientID)                
                
             END                              
             -- apply default setting for employee. used for Mobile APP to set notification                
            INSERT INTO CommunityMemberConfiguration(                
             CommunityMemberID                
             ,HideDeclinedEvents                
             ,NotifyOnEventInvitation                
             )                
            VALUES(                
             @CommunityMemberID                
             ,0                
             ,1                
             )                 
                                     
            IF @CommunityMemberID>0                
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
                 'Invitation for join Team',                
                 @EmailBodyReplace,                
                 GETDATE(),                
                 1, -- community mail                
                 2, -- candidate                           
                 1                
                );                
              SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');                
                            Set @FirstEmailtoCandidateID = @EmailToCandidateID                
                
              IF @EmailToCandidateID <> 0                
               BEGIN                
                EXEC usp_IU_Replica_EmailToCandidate @EmailToCandidateID;                
               END                
       END                
           END                
                                END                
                             SET @Min = @Min + 1;                
      END                
                              
    END                
            SELECT @FirstEmailtoCandidateID;                
                
                   
                   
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

