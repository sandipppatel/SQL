CREATE PROCEDURE[dbo].[Usp_SC_U_UserProfile]        
-- =============================================        
-- Author  : Aravindhan        
-- Create date : 02/15/2022        
-- Description : Update User Account - Employer User Profile        
-- Revised By   : Aravindhan ; Revised On : 29-Apr-2022 ; Reason : Training field is added in th screen         
-- EXEC command :         
-- select top 5 * from errorhandling        
-- ============================================        
-- Modified By Aravindhan        
-- Modified On : 02-May-2022,        
-- Reason: Client to be generated on TalentArbor when TalentArbor talent cahnnel is added        
-- ============================================        
-- Modified By Aravindhan        
-- Modified On : 23-May-2022,        
-- Reason: Job Scan Url (temp as user specific) field is included        
-- ============================================        
-- Modified By Aravindhan        
-- Modified On : 31-May-2022,        
-- Reason: Included SP for Insertion of entry in clientHiriringManager in TalentArbor on TalentArbor Channel Subscription        
-- ============================================        
-- Modified By Aravindhan        
-- Modified On : 27-Jun-2022,        
-- Reason: Modified JobScan Url from user specific to client specific        
-- ============================================        
-- Modified By Aravindhan        
-- Modified On : 28-Jun-2022,        
-- Reason: included sourcing method specific to client specific        
-- ============================================        
-- Modified By Aravindhan        
-- Modified On : 22-May-2023,        
-- Reason: commented the JobRevision History script        
-- ============================================        
-- Modified By Vaibhavi        
-- Modified On : 29-June-2025  
-- Reason: Update ClientMaster set Active = 1  
-- ============================================
-- Modified By Vaibhavi        
-- Modified On : 1-July-2025  
-- Reason: TalentChannelwise subscription make client inactive -> commented this logic  
-- ============================================
/*        
DECLARE @dt TT_SC_ClientTalentChannelTxnType        
         
INSERT INTO @dt        
SELECT 3        
UNION ALL        
SELECT 4        
EXEC Usp_SC_U_UserProfile  'Haresh','kyada','haresh@rangam.com','987-845-5666','Rangam Consultants Inc.',null,6,5,0,'Vancouver','British Columbia','BC','Canada','CA','V6K 2L2','3214 West 10th Avenue,Metro Vancouver',49.123,-129.123,6,'12 Hours HH:MM AM/PM
  
    
      
        
        
        
','        
MM/DD/YYYY',1,        
'IndicatorDashboard','6',@dt        
*/        
-- =============================================         
 @FirstName VARCHAR(50) = NULL -- CommunityMemberProfile(FirstName)        
,@LastName VARCHAR(50) = NULL -- CommunityMemberProfile(LastName)        
,@HiringManagerEmail VARCHAR(255) = NULL --ClientContactTxn(Email),UserMaster(UserEmail),CommunityMemberMaster(Email)        
,@Phone VARCHAR(100) = NULL --ClientHiringManagerMaster(Phone),ClientContactTxn(ContactNumber),UserMaster(WorkPhone),CommunityMemberProfile(PhoneNo)        
,@OrganizationName VARCHAR(100) = NULL  --Clientmaster(ClientName),CommunityClient(CommunityClientName)        
--@HiringManagerName--ClientHiringManagerMaster(ClientHiringManagerName),ClientContactTxn(ClientContactName),UserMaster(DisplayUserName)        
,@JobTitleText VARCHAR(200) = NULL        
,@UserID INT = 0                    
,@ClientID INT = 0        
,@ZIPCodeID INT = 0        
,@CityName VARCHAR(100) = NULL        
,@StateName VARCHAR(100) = NULL        
,@StateShortName VARCHAR(3)=NULL        
,@CountryName VARCHAR(100)=NULL        
,@CountryShortName VARCHAR(5)=NULL        
,@ZIPCode VARCHAR(8) = NULL        
,@Address VARCHAR(250)=NULL        
,@Latitude NUMERIC(9, 6) = NULL        
,@Longitude NUMERIC(9, 6) = NULL        
--,@Latitude NUMERIC(9, 6) = NULL        
--,@Longitude NUMERIC(9, 6) = NULL        
,@TimeZone INT = 0        
,@DateFormat VARCHAR(50) = NULL        
,@TimeFormat VARCHAR(50) = NULL        
--,@WeekDay INT = 1        
--,@Calender INT = 1        
,@Language INT = 0        
,@HomePagePreference VARCHAR(50) = NULL        
,@JobRevisionHistory VARCHAR(50) = NULL        
,@dtTable TT_SC_ClientTalentChannelTxnType READONLY        
,@Key_Text_HomePagePref VARCHAR(100)='HomePagePreference'        
 ,@Key_Text_JobRevisionHistory  VARCHAR(50) = 'JobRevisionHistory'        
 ,@training varchar(50) = NULL        
 ,@Key_Text_Training varchar(50) = 'Training'        
 ,@Key_Text_JobScanUrl VARCHAR(50) = 'JobScanUrl'      
 ,@Key_Text_SourcingMethod VARCHAR(50) = 'SourcingMethod'        
 ,@JobScanUrl VARCHAR(250) = NULL        
 ,@SourcingMethod VARCHAR(50) = NULL        
--- 1=USA        
AS        
BEGIN        
BEGIN TRY        
 SET NOCOUNT ON;                       
  --BEGIN TRANSACTION;               
     BEGIN        
        
  DECLARE @ClientHiringManagerID INT = 0;            
  DECLARE @UMExtension VARCHAR(100);        
  DECLARE @UMLinkedInProfile VARCHAR(250);        
    SELECT        
        @UMExtension = UM.Extension,        
        @UMLinkedInProfile = UM.LinkedInProfile        
        FROM Usermaster UM where UserID = @UserID                            
                                                                                                                              
                     
          
          
------------------------------------ Job Title Text Insert/Update Begin ----------------------------------------------------------------------------------        
  DECLARE @JobTitleID INT = NULL;        
        
   IF @JobTitleText IS NOT NULL        
                        AND @JobTitleText <> ''        
                         BEGIN        
                             EXEC Usp_SC_IU_JobTitleMaster        
                                  @JobTitleID OUTPUT,        
                                  @JobTitleText;        
                         END;        
        
------------------------------------ Job Title Text Insert/Update END ----------------------------------------------------------------------------------        
   DECLARE @HiringManagerName VARCHAR(100);        
   SET @HiringManagerName = CONCAT(@FirstName,' ',@LastName);        
        
   DECLARE @RoleID INT = 0;DECLARE @UserEmailID VARCHAR(255);DECLARE @Password VARCHAR(255);        
   SELECT @RoleID = RoleID,@UserEmailID=UserEmail,@Password = Password FROM UserMaster WITH(NOLOCK) WHERE UserID = @userID;        
        
   DECLARE @AddressID INT = 0;           
   IF @RoleID = 9        
   BEGIN        
    UPDATE ClientMaster SET ClientName = @OrganizationName         
    WHERE ClientID = @ClientID          
            
    UPDATE ClientContactTxn SET              
    ContactNumber = @Phone,ClientContactName = @HiringManagerName        
    WHERE ClientID = @ClientID AND Email=@UserEmailID        
        
    UPDATE CommunityClient SET CommunityClientName = @OrganizationName        
    WHERE ClientID = @ClientID          
   END        
------------------ BILLING ADDRESS START  ----------------------        
    DECLARE @tblZipcodeID TABLE(ID INT)        
    INSERT INTO @tblZipcodeID (ID)        
    EXEC Usp_SC_IU_ZIPCodeMaster 0,@ZIPCode,@CityName,@StateName,@StateShortName,@CountryName,@CountryShortName,@Latitude,@Longitude,null,null        
           
    SELECT @ZipcodeID =ID FROM @tblZipcodeID               
    IF(@ZipcodeID>0)        
     BEGIN        
      IF EXISTS (SELECT 1 FROM ClientAddresstxn WITH(NOLOCK) WHERE clientID=@clientID)        
       BEGIN        
        SELECT @AddressID=AddressID FROM ClientAddresstxn  WITH(NOLOCK) WHERE clientID=@clientID        
        UPDATE AddressMaster SET Address1=@Address,ZIPCodeID=@ZIPCodeID WHERE AddressID=@AddressID        
       END        
      ELSE        
       BEGIN        
        INSERT into Addressmaster(Address1,Address2,ZIPCodeID,CompanyID) VALUES(@Address,null,@ZipCodeID,1)         
        SET @AddressID=IDENT_CURRENT('AddressMaster')        
        INSERT INTO ClientAddresstxn(ClientID,AddressID,CompanyID) VALUES( @ClientID,@AddressID,1 )        
       END        
     END        
        
        
------------------ BILLING ADDRESS END  ----------------------        
        
                  
           
   UPDATE ClientHiringManagerMaster SET Phone = @Phone, ClientHiringManagerName = @HiringManagerName           
   WHERE ClientID = @ClientID AND Email IN (SELECT useremail FROM usermaster WITH(NOLOCK) WHERE UserID = @userID)          
               
   UPDATE CommunityMemberProfile SET FirstName = @FirstName,LastName = @LastName,PhoneNo = @Phone        
   WHERE CommunityMemberID IN  (SELECT CommunityMemberID FROM UserCommunityMappingTxn WITH(NOLOCK) WHERE UserID = @userID)         
              
   UPDATE UserMaster SET             
    DisplayUsername = @HiringManagerName ,WorkPhone = @Phone,JobTitleID = @JobTitleID        
   WHERE UserID= @userID        
        
        
------------------------------------ Local Setting  Insert/Update Begin ----------------------------------------------------------------------------------         
   IF EXISTS (SELECT 1 FROM LocalSettings WITH(NOLOCK) WHERE UserID=@UserID)        
    BEGIN        
       UPDATE [dbo].[LocalSettings] SET        
       [TimeZone] = @TimeZone        
       ,[DateFormat] = @DateFormat        
       ,[TimeFormat] = @TimeFormat        
       ,[WeekDay] = 1        
       ,[Calender] = 1        
       ,[Language] = @Language                   
       ,[ModifiedBy] = @UserID        
       ,[ModifiedDate] = GETDATE()        
       WHERE [UserID] = @UserID        
      END         
            
     ELSE        
     BEGIN        
     INSERT INTO [dbo].[LocalSettings]        
        ([TimeZone]        
        ,[DateFormat]        
        ,[TimeFormat]        
        ,[WeekDay]        
        ,[Calender]        
        ,[Language]        
        ,[CreatedBy]        
        ,[CreatedDate]                  
        ,[UserID])        
     VALUES         
        (@TimeZone        
        ,@DateFormat        
        ,@TimeFormat        
        ,1        
        ,1        
        ,@Language        
        ,@UserID        
        ,GETDATE()                                 
        ,@UserID)        
    END         
              
------------------------------------ Job Title Text Insert/Update END ----------------------------------------------------------------------------------               
        
------------------------------------ Home Page Preference Begin ----------------------------------------------------------------------------------                 
   IF EXISTS (SELECT 1 FROM UserPreferenceTxn WITH(NOLOCK) WHERE UserID=@UserID and KeyText = @Key_Text_HomePagePref)        
    BEGIN        
     UPDATE UserPreferenceTxn set ValueText = @HomePagePreference WHERE UserID = @UserID and KeyText = @Key_Text_HomePagePref              
    END        
   ELSE        
    BEGIN        
       INSERT INTO UserPreferenceTxn(UserID,ValueText,KeyText) Values(@UserID,@HomePagePreference,@Key_Text_HomePagePref)              
    END         
------------------------------------ Home Page Preference END ----------------------------------------------------------------------------------        
   --IF EXISTS (SELECT 1 FROM UserPreferenceTxn WITH(NOLOCK) WHERE UserID=@UserID  and KeyText = @Key_Text_JobRevisionHistory)        
   -- BEGIN             
   --  UPDATE UserPreferenceTxn set ValueText = @JobRevisionHistory WHERE UserID = @UserID and KeyText = @Key_Text_JobRevisionHistory                   
   -- END        
   --ELSE        
   -- BEGIN               
   --    INSERT INTO UserPreferenceTxn(UserID,ValueText,KeyText) Values(@UserID,@JobRevisionHistory,@Key_Text_JobRevisionHistory)          
   -- END         
        
    DELETE FROM  userpreferencetxn WHERE KeyText = @Key_Text_Training and UserID=@UserID and        
    valuetext NOT IN (SELECT data from dbo.split(@training,','))         
        
    INSERT INTO userpreferencetxn (UserID,KeyText,ValueText)        
    SELECT @UserID,'Training',data from dbo.split(@training,',')  WHERE data NOT IN         
    (SELECT valuetext FROM UserPreferenceTxn WHERE userid = @userID AND KeyText = @Key_Text_Training)        
                 
------------------------------------Job Scan Url ----------------------------------------------------------------------------------        
           
   IF @JobScanUrl IS null        
   BEGIN        
   SELECT @JobScanUrl = ''        
   END        
           
   IF @SourcingMethod IS null        
   BEGIN        
   SELECT @SourcingMethod = ''        
   END        
   IF EXISTS (SELECT 1 FROM ClientPreferenceTxn WITH(NOLOCK) WHERE ClientID=@ClientID  and KeyText = @Key_Text_JobScanUrl)        
    BEGIN             
     UPDATE ClientPreferenceTxn set ValueText = @JobScanUrl WHERE ClientID=@ClientID and KeyText = @Key_Text_JobScanUrl                   
    END        
   ELSE      
    BEGIN               
       INSERT INTO ClientPreferenceTxn(ClientID,ValueText,KeyText) Values(@ClientID,@JobScanUrl,@Key_Text_JobScanUrl)          
    END         
            
   IF EXISTS (SELECT 1 FROM ClientPreferenceTxn WITH(NOLOCK) WHERE ClientID=@ClientID  and KeyText = @Key_Text_SourcingMethod)        
    BEGIN             
     UPDATE ClientPreferenceTxn set ValueText = @SourcingMethod WHERE ClientID=@ClientID and KeyText = @Key_Text_SourcingMethod                   
    END        
   ELSE        
    BEGIN               
       INSERT INTO ClientPreferenceTxn(ClientID,ValueText,KeyText) Values(@ClientID,@SourcingMethod,@Key_Text_SourcingMethod)          
    END                   
          
------------------------------------ Talent Channel Insert/Update Begin ----------------------------------------------------------------------------------           
        
     UPDATE ClientTalentChannelTxn SET IsActive=1        
      ,ModifiedBy=@UserID        
      ,ModifiedDate=GETDATE()        
     WHERE TalentChannelID IN(SELECT TalentChannelID FROM @dtTable)        
     AND ClientID=@ClientID        
        
     UPDATE ClientTalentChannelTxn SET IsActive=0        
      ,ModifiedBy=@UserID        
      ,ModifiedDate=GETDATE()        
     WHERE TalentChannelID NOT IN(SELECT TalentChannelID FROM @dtTable)        
     AND ClientID=@ClientID        
           
     INSERT INTO ClientTalentChannelTxn(ClientID,TalentChannelID,CreatedBy,CreatedDate,IsActive)        
     SELECT @clientID,TalentChannelID,@UserID,GETDATE(),1        
     FROM @dtTable        
     WHERE TalentChannelID NOT IN (SELECT TalentChannelID FROM ClientTalentChannelTxn WITH(NOLOCK) WHERE ClientID=@ClientID)        
    ---------------Making Client Entry in TalentArbor When TalentArbor TalentChannel is Added--------        
        
     --- Inserted first time and active        
     IF EXISTS(SELECT  1 from ClientTalentChannelTxn WITH(NOLOCK) WHERE ClientID = @ClientID AND  TalentChannelID = 3        
      AND ISACTIVE = 1 )        
      BEGIN             
       EXEC TalentArbor.DBO.USP_SC_IU_CLIENTMASTER         
             @ClientID,        
             @OrganizationName,        
             @HiringManagerEmail,        
             @Phone,        
             1        
        EXEC TalentArbor.DBO.Usp_SC_IU_ClientHiringManagerMaster         
             @ClientHiringManagerID,        
             @HiringManagerName,        
             @ClientID,                     
             NULL,                    
             @JobTitleText,                           
             @HiringManagerEmail,                          
             @Phone,                           
             NULL,                          
             @UMExtension,                    
             @Address,                        
             @ZIPCode,                        
             @ZIPCodeID,                      
             1,                       
             @UMLinkedInProfile,                
             @Password         
                          
     END         
        
 --    --Case When TalentArbor is removed then client should be made inactive in TalentArbor          
 --    IF EXISTS(SELECT  1 from ClientTalentChannelTxn WITH(NOLOCK) WHERE ClientID = @ClientID AND  TalentChannelID = 3        
 --     AND ISACTIVE = 0 )             
 --     BEGIN        
 --      EXEC TalentArbor.DBO.USP_SC_IU_CLIENTMASTER          
 --            @ClientID,        
 --            @OrganizationName,        
 --            @HiringManagerEmail,        
 --            @Phone,        
 --            0         
 --       EXEC TalentArbor.DBO.Usp_SC_IU_ClientHiringManagerMaster         
 --            @ClientHiringManagerID,        
 --            @HiringManagerName,        
 --            @ClientID,                     
 --            NULL,                    
 --            @JobTitleText,                           
 --            @HiringManagerEmail,                          
 --            @Phone,                           
 --            NULL,                          
 --            @UMExtension,                    
 --            @Address,                        
 --            @ZIPCode,                        
 --@ZIPCodeID,                      
 --            1,---@IsActive,                      
 --            @UMLinkedInProfile,                
 --            @Password                      
 --    END         
          
	-- -- update IsActive = 1 for Client  
	-- UPDATE ClientMaster SET IsActive = 1 WHERE ClientID = @ClientID;  
  END;                                                               
  --COMMIT TRANSACTION;         
        
 SELECT 1;        
 SET NOCOUNT OFF;        
 END TRY        
 BEGIN CATCH        
  EXEC dbo.uspErrorHandling;        
 END CATCH;        
END;

GO

