CREATE PROCEDURE[dbo].[usp_sc_I_Employer_Registration]                  
-- =============================================                  
-- Author: Haresh Kyada                  
-- Create date: 23 Nov 2021                  
-- Description: Register employer from home of SocurceConnect                   
-- Affected Tables: ClientMaster, ClientHiringManagerMaster, UserMaster, ClientUserTxn, ClientContactTxn, CommunityClient, CommunityRoleTxn, CommunityClientLogo,                  
-- CommunityMemberMaster, CommunityClientMemberTxn, CommunityMemberProfile, CommunityMemberActivation, CommunityMemberRoleTxn, CommunityMemberConfiguration                  
                  
-- EXEC usp_sc_I_Employer_Registration 'MZfLWPl3j3UuTt5b+wyd3A==','rangam.com','Rangam SourceConnect','Haresh Kyada','haresh@rangam.com','9898989898',1,0,1                  
                  
-- =============================================                  
-- Revised By  : Aravindhan. R                  
-- Revised On  : 10-May-2022                  
-- Description : Local Settings fleds Values are included for the user with the use of AppConfig Default Value                  
                  
-- ============================================                  
-- Modified By Aravindhan                  
-- Modifoed On : 31-May-2022,                  
-- Reason: Included SP for Insertion of entry in clientHiriringManager in sourcePros when sourcepros Channel subscribed by client                
              
-- Modified By Hrishikesh Nangare                  
-- Modifoed On : 19-March-2025,                  
-- Reason: added insert statement for UserRoles              
            
/*            
Date  Name  History            
29-05-25 Suchit  Registration source added  
27-06-25 Vaibhavi Clientmaster, ClientHiringManagerMaster, ClientContactTxn - set to IsActive = true  
20-08-25 Brajesh  @CompanyUsertypeID again bind after the roleid is being set under hiring manager email condition
04-12-25 Karan    Add validation for OrganizationName
*/            
-- ============================================                  
@Pwd VARCHAR(100) = NULL                  
, @EmailDomain VARCHAR(100) = NULL                  
, @OrganizationName VARCHAR(100) = NULL                  
, @FirstName VARCHAR(50) = NULL                  
, @LastName VARCHAR(50) = NULL                  
, @HiringManagerEmail VARCHAR(255) = NULL                  
, @Phone VARCHAR(100) = NULL                  
, @CompanyID INT = 1                  
, @ClientID INT = 0                  
, @LocationID INT = 1 --- 1=USA                  
, @PasswordHashEncoded NVARCHAR(4000) = NULL                  
, @Salt AS VARBINARY(32) = NULL            
, @RegistrationSourceMasterID AS INT = NULL            
                  
--,@CommunityAdminEmail VARCHAR(255) = NULL                  
--,@Logo NVARCHAR(MAX) = NULL                  
--,@Slogan VARCHAR(100) = NULL                  
--,@SAUserID INT = 0 -- createby user id if user registered from ATS                  
--,@TxnCompanyID INT = 0                  
--,@IsFromInvite BIT = 1 -- from invitation                   
--,@WPReadiness VARCHAR(100) = NULL --Work Place readiness                  
--FOR SA INDIA Registration Process                  
--,@ClientWebsite VARCHAR(100) = NULL --SAIN                  
--,@HireIndividual INT = 0 --SAIN                  
--,@HireIndividualOther VARCHAR(255) = NULL --SAIN                  
--,@JobWork VARCHAR(20) = NULL --SAIN                  
--,@JobDuration VARCHAR(20) = NULL --SAIN                  
--,@WannaJoin BIT = 0 --SAIN                  
--,@IsSAIN AS BIT = 0 --SAIN                  
AS                  
BEGIN            
 -- SET NOCOUNT ON added to prevent extra result sets from                  
 -- interfering with SELECT statements.                  
 SET NOCOUNT ON;            
                  
 BEGIN TRY                  
  DECLARE @ParticipantCommRoleID INT = 6            
  -- 08-Apr-2022 @CommunityRoleID --Participant by default                                   
  DECLARE @StartDate DATE = '2016-01-01'                  
  ,@EndDate DATE = '2100-12-31'            
                  
                  
  DECLARE @CommunityTypeID INT = 2 -- 2=Employeer and 1=Admin                  
   ,@CommunityRoleID INT = 1 -- 1=Admin                   
   ,@ClientAccountTypeID INT = 1                  
                  
   ,@RoleID INT = 0 -- 13=Hiring Manager                   
   ,@ClientTypeID INT = 1            
  -- 1=organization, 2=university                 
                 
                 
                  
  DECLARE @CompanyUserTypeID INT = 0                  
   ,@CommunityClientID INT = 0                  
   ,@CommunityMemberID INT = 0                  
   ,@UserID INT = 0                  
   ,@TenantMasterID INT = 11 -- 11=SourceConnect -- check this value based on database into staging,producation with tenantmaster table                  
   ,@CityID INT = 0                  
   ,@StateID INT = 0               
   ,@ClientContactTxnID INT = 0                  
   ,@ClientStatusMasterId INT = 1 -- byb default new emplyer is in Pending Status for approval                  
   ,@CreatedOrModifiedBy INT = 1 --auto generate userid                  
   ,@IsActive BIT = 1                  
   ,@IsRemote BIT = 0                  
   ,@IsCallScriptEnabled BIT = 0                  
   ,@IsEligibleForIncentive BIT = 0                  
   ,@IsTwoStepEnable BIT = 0                  
   ,@ClientHiringManagerID INT = 0                  
   ,@HiringManagerName VARCHAR(100)                
   ,@NewEmailDomain VARCHAR(255)                  
   ,@DefLanguageID INT = 0            
          
  SELECT            
   @RoleID = KeyValue            
  FROM AppConfig            
  WHERE KeyText = 'EmployerRole.HiringManager'            
            
  SET @HiringManagerName = CONCAT(@FirstName, ' ', @LastName)            
  SET @NewEmailDomain = SUBSTRING(@HiringManagerEmail, CHARINDEX('@', @HiringManagerEmail) + 1, LEN(@HiringManagerEmail))-- AS [Domain]                      
  SET @Pwd = ISNULL(@Pwd, 'aJ5zPXMfmfg=');            
            
  --for Role based access                  
  SELECT            
   @CompanyUserTypeID = CompanyUserTypeID            
  FROM RoleMaster WITH (NOLOCK)            
  WHERE RoleID = @RoleID;            
            
  SELECT            
   @DefLanguageID = KeyValue            
  FROM AppConfig WITH (NOLOCK)            
  WHERE KeyText = 'Language.English';            
            
  IF @CompanyID = 0            
  BEGIN            
   SET @CompanyID = 1;                    
  END;            
            
  IF @CityID = 0            
  BEGIN            
  SET           
   @CityID = NULL;            
  END;            
          
  IF @StateID = 0            
  BEGIN            
   SET @StateID = NULL;           
  END;            
   
  
 SET @OrganizationName = LTRIM(RTRIM(@OrganizationName));


 IF @OrganizationName LIKE '%[^A-Za-z0-9 ]%'
   BEGIN
   Select 'OrganizationName contains invalid characters'
    -- RAISERROR('OrganizationName contains invalid characters.', 16, 1);
   RETURN;
   END
            
  IF EXISTS (SELECT            
   1            
   FROM CommunityClient WITH (NOLOCK)            
   WHERE CommunityClientName = @OrganizationName)            
  BEGIN            
   SET @CommunityRoleID = 3 -- 3=Hiring Manager                  
   SET @CommunityTypeID = 2            
    -- 2 not for admin                  
  END            
                  
  IF LEN(@OrganizationName) > 0                  
     AND EXISTS (SELECT            
    1            
   FROM ClientMaster WITH (NOLOCK)            
   WHERE ClientName = @OrganizationName)            
  AND @ClientID = 0            
  BEGIN            
   SELECT            
    @ClientID = ClientID            
   FROM ClientMaster WITH (NOLOCK)            
   WHERE ClientName = @OrganizationName            
  END            
            
  IF LEN(@HiringManagerEmail) > 0            
  BEGIN            
   IF LEN(@OrganizationName) > 0            
   BEGIN            
    IF NOT EXISTS (SELECT            
       1            
      FROM ClientMaster WITH (NOLOCK)            
      WHERE ClientID = @ClientID)            
    BEGIN            
     SELECT @RoleID = KeyValue FROM AppConfig WHERE KeyText = 'EmployerRole.GlobalProgramManager';
	 SELECT @CompanyUserTypeID = CompanyUserTypeID FROM RoleMaster WITH (NOLOCK) WHERE RoleID = @RoleID;    

     INSERT INTO [dbo].ClientMaster (ClientName,            
     CompanyID,            
     Email,            
     IsActive,            
     ClientAccountTypeID,            
     CreatedDate,            
     ShortName,            
     ClientTypeID)            
      VALUES (RTRIM(LTRIM(@OrganizationName)), @CompanyID, RTRIM(LTRIM(LOWER(@HiringManagerEmail))), @IsActive, @ClientAccountTypeID, GETDATE(), NULL, @ClientTypeID);            
            
     SET @ClientID = IDENT_CURRENT('ClientMaster')            
            
  insert into ClientAtsTxn(ClientID,MappingClientID,CompanyID)    
  VALUES(@ClientID, @ClientID, 1);    
    
     INSERT INTO ClientStatusTxn (ClientID, ClientStatusMasterId, Reason, CreatedDate, CreatedBy)            
     VALUES (@ClientID, @ClientStatusMasterId, NULL, GETDATE(), @CreatedOrModifiedBy);            
            
     INSERT INTO DomainMaster (ClientID, EmailDomain)            
     VALUES (@ClientID, @NewEmailDomain)            
    END            
   END            
          
   IF EXISTS (SELECT 1 FROM ClientHiringManagerMaster WITH (NOLOCK) WHERE Email = @HiringManagerEmail AND ClientID = @ClientID)            
   BEGIN            
    SELECT            
     @ClientHiringManagerID = ClientHiringManagerID            
    FROM ClientHiringManagerMaster WITH (NOLOCK)            
    WHERE Email = @HiringManagerEmail            
    AND ClientID = @ClientID            
   END            
          
   IF @ClientID > 0            
   AND LEN(@HiringManagerName) > 0            
   AND NOT EXISTS (SELECT 1 FROM ClientHiringManagerMaster WITH (NOLOCK) WHERE Email = @HiringManagerEmail AND ClientID = @ClientID)            
   BEGIN            
    INSERT INTO ClientHiringManagerMaster (ClientHiringManagerName            
    , ClientID            
    , Email            
    , Phone            
    , CreatedDate            
    , CompanyID            
    , Title  
 , IsActive)            
     VALUES (@HiringManagerName, @ClientID, @HiringManagerEmail, @Phone, GETDATE(), @CompanyID, '', @IsActive)            
            
    SET @ClientHiringManagerID = IDENT_CURRENT('ClientHiringManagerMaster');            
    --Client Contact Transaction                  
            
    INSERT INTO ClientContactTxn (ClientID            
    , ClientContactName            
    , Email            
    , ContactNumber            
    , CreatedBy            
    , CreatedDate            
    , Title  
 , IsActive)            
     VALUES (@ClientID, RTRIM(LTRIM(@HiringManagerName)), RTRIM(LTRIM(LOWER(@HiringManagerEmail))), RTRIM(LTRIM(@Phone)), NULL, GETDATE(), 'Manager', @IsActive)            
            
    SET @ClientContactTxnID = IDENT_CURRENT('ClientContactTxn');            
                 
     --below query is used if register user for SA INDIA                  
                  
     --IF(@ClientContactTxnID > 0 AND @IsSAIN = 1)                  
     -- BEGIN                  
     --  INSERT INTO ClientEnrollTxn(                  
     --   ClientContactTxnID                  
     --   ,ClientID                  
     --   ,HireIndividual                  
     --   ,HireIndividualOther                  
     --   ,JobWork                  
     --   ,JobDuration                  
     --   ,WannaJoin)                  
     --  VALUES(                  
     --   @ClientContactTxnID        --   ,@ClientID                  
     --   ,@HireIndividual                  
     --   ,RTRIM(LTRIM(@HireIndividualOther))                  
     --   ,RTRIM(LTRIM(@JobWork))                  
     --   ,RTRIM(LTRIM(@JobDuration))                  
     --   ,@WannaJoin)                  
     -- END                  
                  
     --end of insert client contact transaction                  
                  
    IF NOT EXISTS (SELECT 1 FROM UserMaster UM WITH (NOLOCK) WHERE UserEmail = @HiringManagerEmail)            
    BEGIN            
     IF (LEN(@Pwd) > 0  AND EXISTS (SELECT 1 FROM RoleMaster WITH (NOLOCK) WHERE RoleID = @RoleID))            
     BEGIN            
      INSERT INTO [dbo].UserMaster (UserEmail            
      , Password            
 , LocationID            
      , RoleID            
      , IsActive            
      , IsRemote            
      , DisplayUserName            
      , WorkPhone            
      , Extension            
      , CompanyID            
      , IsCallScriptEnabled            
      , CellPhone            
      , CityID            
      , StateID            
      , CreatedDate            
      , ModifiedDate            
      , LinkedInProfile            
      , PositionGroupMasterID            
      , IsTwoStepEnable            
      , JobTitleID            
      , PasswordHashEncoded            
      , Salt)            
       VALUES (@HiringManagerEmail, @Pwd, @LocationID,--fix value                  
       @RoleID,--fix value                  
       @IsActive,--fix value                  
       @IsRemote,--fix value                  
       @HiringManagerName, @Phone, NULL, @CompanyID,--fix value                  
       @IsCallScriptEnabled,--fix value                  
       NULL, NULL, NULL, GETDATE(), NULL, NULL, NULL, @IsTwoStepEnable,--fix value                  
       NULL, @PasswordHashEncoded, @Salt);            
      SET @UserID = IDENT_CURRENT('UserMaster');            
                          
      IF (@UserID > 0)                  
      BEGIN          
              
       --Manage user transcation to identify client                  
       EXEC Usp_SC_IU_ManageUserRoleTxn @UserID            
         ,@RoleID            
         ,@ClientID            
         ,@CompanyID            
            
       INSERT INTO [dbo].[LocalSettings] ([TimeZone]            
       , [DateFormat]            
       , [TimeFormat]            
       , [WeekDay]            
       , [Calender]            
       , [Language]            
       , [CreatedBy]            
       , [CreatedDate]            
       , [UserID])            
        VALUES (6, 'MM/DD/YYYY', 'HH:MM tt', 1, 1, @DefLanguageID, @UserID, GETDATE(), @UserID)            
            
       INSERT INTO [dbo].[UserRoles] (UserID,            
     RoleID,            
     CompanyID)            
      VALUES (@UserID, @RoleID, @CompanyID)            
      END            
           
      IF (@CompanyUserTypeID = 2 AND @UserID > 0)            
      BEGIN            
       IF @ClientHiringManagerID = 0            
       BEGIN            
        SET @ClientHiringManagerID = NULL            
       END            
                          
       IF NOT EXISTS (SELECT 1 FROM ClientUserTxn WITH (NOLOCK) WHERE ClientID = @ClientID  AND UserID = @UserID)            
       BEGIN            
        INSERT INTO ClientUserTxn (ClientID            
        , UserID            
        , ClientHiringManagerID)            
         VALUES (@ClientID, @UserID, @ClientHiringManagerID)            
    EXEC usp_SC_IU_Employer_UserPermission @ClientID          
       END            
          
       IF NOT EXISTS (SELECT  1 FROM UserActiveTo WITH (NOLOCK) WHERE UserID = @UserID AND @IsActive = 0)            
       BEGIN            
        INSERT INTO UserActiveTo (UserActiveToDate            
        , UserID            
        , CompanyID)            
         VALUES (GETDATE(), @UserID, @CompanyID)            
       END            
      END            
     END            
    END            
            
    ------------INSERT row into   Talent Channel-----                  
            
    INSERT INTO ClientTalentChannelTxn (ClientID, TalentChannelID, CreatedBy, CreatedDate, IsActive)            
    VALUES (@ClientID, 2, 1, GETDATE(), 1),--SourceAbled channel                  
     (@ClientID, 3, 1, GETDATE(), 1) -- Sourcepros Channel                  
            
    ---------------Making Client Entry in SOURCEPROS When SOURCEPROS TalentChannel is Added--------                  
            
    --- Inserted first time and active                  
    --IF EXISTS (SELECT                  
    --   1                  
    --  FROM ClientTalentChannelTxn WITH (NOLOCK)                  
    --  WHERE ClientID = @ClientID         
    --  AND TalentChannelID = 3                  
    --  AND ISACTIVE = 1)                  
    --BEGIN                  
    --EXEC TalentArbor.Dbo.USP_SC_IU_CLIENTMASTER @ClientID                  
    --            ,@OrganizationName                  
    --            ,@HiringManagerEmail                  
    --            ,@Phone                  
    --            ,1                  
    --IF NOT EXISTS (SELECT                  
    --   1                  
    --  FROM ClientMappingWithSourcePros WITH (NOLOCK)                  
    --  WHERE SourceAbledClientID = @ClientID)                  
    --BEGIN                  
    -- DECLARE @SPClientID INT = 0                  
    -- SELECT                  
    --  @SPClientID = ClientID                  
    -- FROM TalentArbor.Dbo.ClientAtsTxn WITH (NOLOCK)               
    -- WHERE MappingClientID = @ClientID                  
 -- IF (@SPClientID > 0)                  
    -- BEGIN                  
    --  INSERT INTO ClientMappingWithSourcePros (SourceAbledClientID, SourceProsClientID)                  
    --   VALUES (@ClientID, @SPClientID)                  
    -- END                  
    --END                  
            
    --END                  
            
    --IF @ClientID > 0                  
    -- AND EXISTS (SELECT                  
    --   1                  
    --  FROM ClientTalentChannelTxn WITH (NOLOCK)                  
    --  WHERE ClientID = @ClientID                  
    --  AND TalentChannelID = 3                  
    --  AND ISACTIVE = 1)                  
    --BEGIN                  
    -- DECLARE @SPClientHiringManagerID INT = 0;                  
    -- DECLARE @UMExtension VARCHAR(100);                  
    -- DECLARE @UMLinkedInProfile VARCHAR(250);                  
            
    -- SELECT                  
    --  @UMExtension = UM.Extension                  
    --    ,@UMLinkedInProfile = UM.LinkedInProfile                  
    -- FROM Usermaster UM                  
    -- WHERE UserID = @UserID                  
    -- BEGIN                  
    --  EXEC TalentArbor.Dbo.Usp_SC_IU_ClientHiringManagerMaster @SPClientHiringManagerID                  
    --                  ,@HiringManagerName                  
    --                  ,@ClientID                  
    --                  ,NULL                  
    --                  ,''                  
    --                  ,@HiringManagerEmail                  
    --                  ,@Phone                  
    --                  ,NULL                  
    --                  ,@UMExtension                  
    --                  ,NULL                  
    --                  ,NULL                  
    --                  ,NULL                  
   --                  ,1                  
    --                  ,---@IsActive,                                
    --                @UMLinkedInProfile                  
    --                  ,@Pwd                  
    --                  ,@PasswordHashEncoded                  
    --                  ,@Salt                  
            
    -- END                  
    --END                  
            
            
    --Register user into community member -- for second time if user enter existing compnay name than do not insert or create the community                  
            
    IF NOT EXISTS (SELECT 1 FROM CommunityClient WITH (NOLOCK) WHERE ClientID = @ClientID AND CommunityClientName = @OrganizationName)            
    BEGIN            
     INSERT INTO CommunityClient (CommunityClientName            
     , ClientID            
     , DomainName            
     , SiteURL            
     , IsPrivate)            
      VALUES (@OrganizationName, @ClientID, @EmailDomain, NULL, NULL)            
            
     SET @CommunityClientID = IDENT_CURRENT('CommunityClient');            
                  
                  
     IF EXISTS (SELECT 1 FROM ClientMaster (NOLOCK) WHERE ClientID = @ClientID AND ClientTypeID = @ClientTypeID)            
     BEGIN          
      --Company Trainer-2,Hiring Manager-3,Mentor-4,Mentee-5,Participant-6                  
      INSERT INTO CommunityRoleTxn (CommunityClientID, CommunityRoleID)            
       VALUES (@CommunityClientID, 2)            
       , (@CommunityClientID, 3)            
       , (@CommunityClientID, 4)            
       , (@CommunityClientID, 5)            
       , (@CommunityClientID, 6)            
     END            
    END            
    ELSE            
    BEGIN            
     SELECT            
      @CommunityClientID = CommunityClientID            
     FROM CommunityClient WITH (NOLOCK)            
     WHERE ClientID = @ClientID;            
    END            
            
    IF NOT EXISTS (SELECT 1 FROM CommunityMemberMaster WITH (NOLOCK) WHERE Email = @HiringManagerEmail)            
    BEGIN            
     INSERT INTO [CommunityMemberMaster] ([Email]            
     , [Password]            
     , [CommunityMemberTypeID]            
     , [RegisteredDate]            
     , [JSEmail]            
     , [TenantMasterId]            
     , [WantToAttendInterviewTraining]            
     , [WantToIsAttendIUTraining]            
     , PasswordHashEncoded            
     , Salt)            
      VALUES (@HiringManagerEmail, @Pwd, @CommunityTypeID, GETDATE(), NULL, @TenantMasterID, NULL, NULL, @PasswordHashEncoded, @Salt);            
            
     SET @CommunityMemberID = IDENT_CURRENT('CommunityMemberMaster');            
                  
     IF @CommunityMemberID > 0                  
     BEGIN            
      INSERT INTO [dbo].[CommunityClientMemberTxn] (CommunityMemberID, CommunityClientID)            
      VALUES (@CommunityMemberID, @CommunityClientID)            
            
      IF @UserID > 0            
      BEGIN            
       INSERT INTO UserCommunityMappingTxn (CommunityMemberID, UserID)            
       VALUES (@CommunityMemberID, @UserID)            
      END            
            
      INSERT INTO CommunityMemberProfile (CommunityMemberID            
      , FirstName            
      , LastName            
      , CreatedDate            
      , ModifiedDate            
      , PhoneNo)            
       VALUES (@CommunityMemberID, @FirstName, @LastName, GETDATE(), NULL, @Phone);            
            
      INSERT INTO CommunityMemberActivation ([CommunityMemberID]            
      , [IsActive]            
      , [ActivationDate]            
      , [DeactivationDate]            
      , [CommunityMemberRegistrationID])            
       VALUES (@CommunityMemberID, 1, GETDATE(), NULL, NULL);            
            
      -- add member as participant                  
            
      IF (@CommunityRoleID IS NOT NULL AND @CommunityRoleID > 0)            
      BEGIN            
       INSERT INTO CommunityMemberRoleTxn ([CommunityMemberID]            
       , [CommunityRoleID]            
       , [CreatedDate]            
       , [Description]            
       , IsApproved            
       , CommunityClientID)            
        VALUES (@CommunityMemberID, @CommunityRoleID --hiring manager                   
        , GETDATE(), '', 1, @CommunityClientID),            
        (@CommunityMemberID, @ParticipantCommRoleID -- 08-Apr-2022 @CommunityRoleID --Participant by default                                   
        , GETDATE(), '', 1, @CommunityClientID)            
      END            
          
      -- apply default setting for employee. used for Mobile APP to set notification                  
      INSERT INTO CommunityMemberConfiguration (CommunityMemberID            
      , HideDeclinedEvents            
      , NotifyOnEventInvitation)            
       VALUES (@CommunityMemberID, 0, 1)            
     END            
    END            
   END            
  END            
            
  -- Insert the registration source            
            
  IF NOT EXISTS (SELECT TOP 1 * FROM ClientRegistrationSourceTxn WITH(NOLOCK) WHERE ClientID = @ClientID)            
  BEGIN            
   INSERT INTO [dbo].[ClientRegistrationSourceTxn]            
        ([RegistrationSourceMasterID]            
        ,[ClientID]            
        ,[IsActive]            
        ,[CreatedBy]            
        ,[CreatedDate] )            
     VALUES            
        (@RegistrationSourceMasterID             
        ,@ClientID            
        ,1            
        ,@UserID            
        ,GETDATE() );            
  END;            
            
  SELECT @ClientID AS Success            
            
  --IF (@ClientID > 0)--free subscription plan              
  --BEGIN            
  -- DECLARE @pstartDate DATETIME = GETDATE()            
  -- DECLARE @pendDate DATETIME = DATEADD(MONTH, 1, GETDATE())            
            
  -- EXEC Usp_SC_Insert_SubscriptionEmployerTxn @SubscriptionEmployerTxnID = 0            
  --  ,@SubscriptionPlanID = 1            
  --  ,@EmployerID = @ClientID            
  --  ,@UserID = 1            
  --  ,@PaymentModeID = 3            
  --  ,@PlanStatusID = 3            
  --  ,@Email = @HiringManagerEmail            
  --  ,@FirstName = @FirstName            
  --  ,@LastName = @LastName            
  --  ,@PayerID = NULL            
  --  ,@PaymentReferenceID = NULL            
  --  ,@PaypalResponse = NULL            
  --  ,@ActualPrice = 0.0      
  --  ,@PaidPrice = 0.0            
  --  ,@DiscountPercentage = 0.0            
  --  ,@PaymentNote = NULL            
  --  ,@PaymentAttachmentFilePath = NULL            
  --  ,@PaymentDate = @pstartDate            
  --  ,@StartDate = @pstartDate            
  --  ,@EndDate = @pendDate            
  --  ,@CreatedOrModifiedBy = 1            
  --  ,@SubscriptionPaypaResponseID = 0            
  --  ,@SubscriptionStatusID = 1            
  --END            
            
 END TRY            
 BEGIN CATCH            
  SELECT            
   0 AS ClientID;            
  EXEC dbo.Usperrorhandling;            
 END CATCH;            
SET NOCOUNT OFF;                    
END;

GO

