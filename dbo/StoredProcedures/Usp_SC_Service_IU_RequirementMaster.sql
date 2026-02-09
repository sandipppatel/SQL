CREATE PROCEDURE[dbo].[Usp_SC_Service_IU_RequirementMaster]        
-- =============================================        
-- Author:  Haresh Kyada        
-- Create date: 08 DEC 2022        
-- Description: Create requirement from read xml file from fieldglass and WorkDay        
--Sr. No.	Updated Date	Updated By		Description
--1			28-Jul-2023		Haresh Kyada	Default Status changed from Open to On Hold
--2			31-Jul-2023		Haresh Kyada	Added comment to Zipcode insert code
--3			22-Aug-2023		Haresh Kyada	Updated CurrencyID from 2 to 1 for production. Please review and read comments in the stored											  procedure before applying to production.
--4			22-Aug-2023		Haresh Kyada	Set default Job Type to Direct Hire for upcoming jobs from Pfizer Workday
--5			29-Aug-2023		Haresh Kyada	Set default values for newly created jobs:
--    										✔ AM Confirmation: Checked
--    										✔ Job Type: Direct Hire (Client)
--    										✔ Job Status: Pipeline (CAB 9779 to move to "On Hold" is no longer valid)
--    										✔ Visa Type: US Citizen
--    										✔ Due Date: Set to Close Date
--    										✔ Slots: 1
--    										✔ Bill Rate: 1.00 USD
--6			10-Oct-2023		Haresh Kyada	Set email alert for updated requirements
--7			08-JUL-2026		Haresh Kyada	set hiring manager active if exist as inactive in clienthiringmanagermaster
--7			13-JAN-2026		Haresh Kyada	set hiring manager search with clientid
-- =============================================        
-- Add the parameters for the stored procedure here         
@VmsXmlTxnID INT=0,         
@JobDescription VARCHAR(MAX)=NULL,        
@JobTitle VARCHAR(200)=NULL,        
@IdValue VARCHAR(20) = NULL,        
@StartDate datetime = NULL,        
@EndDate datetime = NULL,        
@AddressLine VARCHAR(150) = NULL,        
@Zipcode VARCHAR(20) = NULL,        
@CityName VARCHAR(50) = NULL,        
@StateName VARCHAR(50) = NULL,        
@CountryName VARCHAR(50) = NULL,        
@BillRate VARCHAR(10) = NULL,        
@PayRate VARCHAR(10) = NULL,        
@PayrateType VARCHAR(50) = NULL,        
@ContractType VARCHAR(50) = NULL,        
@JobType VARCHAR(50) = NULL,        
@Duration VARCHAR(50) = NULL,        
@HoursPerWeek VARCHAR(20) = NULL,        
@Category VARCHAR(150) = NULL        
,@LastUpdateDate datetime =NULL        
,@HiringManagerName VARCHAR(150) = NULL        
,@HiringManagerEmail VARCHAR(255) = NULL        
,@PrimaryRecruiters  VARCHAR(150) = NULL        
,@RecruiterEmail  VARCHAR(255) = NULL        
        
,@MinRate DECIMAL(8,2)=NULL        
,@MaxRate DECIMAL(8,2)=NULL        
,@ApplyUrl VARCHAR(255) = NULL        
,@DepartmentName VARCHAR(255) = NULL        
,@IsPostingEndDate BIT=0        
,@NumberOfPostition INT=0        
,@TimeType VARCHAR(25) = NULL        
,@WorkerSubType VARCHAR(50) = NULL        
,@TargetHireDate datetime =NULL        
,@TargetEndDate datetime =NULL        
AS        
     BEGIN        
         BEGIN TRY        
            SET NOCOUNT ON;        
            DECLARE @Cnt INT= 0, @ID INT;        
            DECLARE @isJobTitle BIT= 0, @isJobType BIT= 0, @isClient BIT= 0, @isCategory BIT= 0;        
            
    DECLARE @CompanyID INT=14      
 DECLARE @ParentCompanyID INT=1      
 SELECT @ParentCompanyID=KeyValue from Appconfig WITH(NOLOCK) where keytext='RCI.ParentCompany'      
 SELECT @CompanyID=KeyValue from Appconfig WITH(NOLOCK)        
   where keytext='RCI.Company.SourceAbled'      
   DECLARE @pipelineID INT    SELECT @pipelineID=KeyValue from Appconfig WITH(NOLOCK)          where keytext='Requirement.Status.Pipeline'  
     
   DECLARE @CreatedBy INT=55        
   DECLARE @CurrencyID INT=1 -- set in production - 1        
        
   DECLARE @EmailSubject varchar(200)='Alter for New Requirement'        
        
   DECLARE @RequirementID INT=0        
   DECLARE @JobTitleID INT=0        
   DECLARE @JobTypeID INT=0        
   DECLARE @ClientID  INT=0        
   DECLARE @CategoryID INT=6 -- Others        
   DECLARE @RequirementCode VARCHAR(50)=NULL        
        
   DECLARE @AddressID INT=0        
   DECLARE @CountryID INT=0        
   DECLARE @ZipcodeID INT=0        
   DECLARE @CityID INT=0        
           
   DECLARE @VisaID INT=13 --US Citizen        
   DECLARE @Slots INT=1        
   DECLARE @BillRateFromClient DECIMAL(9,2)=0.00        
     
 IF @TargetEndDate < '1753-01-01'  
  SET @TargetEndDate = NULL;  
 IF @TargetHireDate < '1753-01-01'  
  SET @TargetHireDate = NULL;  
     
 IF @StartDate < '1753-01-01'  
  SET @StartDate = NULL;  
 IF @EndDate < '1753-01-01'  
  SET @EndDate = NULL;  
     
   --FIND Client ID From Configuration        
   SELECT @ClientID=ClientID FROM VmsXmlTxn WITH(NOLOCK) WHERE VmsXmlTxnID=@VmsXmlTxnID        
      
   
  
           
   IF(@Category IS NOT NULL AND @Category <>'')        
    BEGIN        
     SELECT TOP 1 @CategoryID=CategoryID FROM CategoryMaster WITH(NOLOCK) WHERE CategoryName=@Category        
    END        
   IF @ClientID>0        
                 BEGIN        
                     SET @isClient = 1;        
              END;        
        
   --insert into errors(ErrorDateTime,ErrorMessage,ErrorDescription,CompanyID)        
   --select getdate(),@LastUpdateDate,@PrimaryRecruiters,1        
        
   --check job title        
   IF EXISTS ( SELECT 1 FROM JobTitleMaster WITH(NOLOCK) WHERE JobTitleText = @JobTitle)        
    BEGIN        
     SELECT @JobTitleID=JobTitleID FROM JobTitleMaster WITH(NOLOCK) WHERE JobTitleText = @JobTitle        
    END        
   ELSE        
    BEGIN        
     INSERT INTO JobTitleMaster(JobTitleText,CompanyID)        
     VALUES(@JobTitle,@ParentCompanyID)        
     SET @JobTitleID= IDENT_CURRENT('JobTitleMaster');        
    END        
   IF(@JobTitleID>0)        
    BEGIN        
        SET @isJobTitle = 1;        
    END;        
        
   --check payrate type        
   --select * from payratetypemaster        
   DECLARE @PayRateTypeID INT=0        
   IF (@PayrateType='Annual')        
    BEGIN        
     SET @PayRateTypeID=5        
    END        
   ELSE IF (@PayrateType='Hourly')          
    BEGIN        
     SET @PayRateTypeID=1        
    END        
   ELSE         
    BEGIN        
     SET @PayRateTypeID=6        
    END        
   --check job type         
   --SELECT * FROM Payratetypemaster         
   IF @TimeType='Full time' AND @WorkerSubType='Regular'        
    BEGIN        
      SET @JobTypeID=5 --Permanent        
      SET @isJobType = 1;        
    END        
   ELSE        
    BEGIN        
     SET @JobTypeID=18 --Direct Hire (Client)        
     SET @isJobType = 1;        
    END        
  
   --         IF EXISTS( SELECT 1 FROM JobTypeMaster WITH (NOLOCK) WHERE JobTypeText = @JobType)        
   --              BEGIN        
   --  SELECT @JobTypeID=JobTypeID FROM JobTypeMaster WITH(NOLOCK) WHERE JobTypeText = @JobType        
   --                 SET @isJobType = 1;        
   --              END;        
   --ELSE        
   -- BEGIN        
   --   SET @JobTypeID=5 --Permanent        
   --   SET @isJobType = 1;        
   -- END        
        
           
   --CHECK end date is exist or not        
   IF(@IsPostingEndDate=0)        
    BEGIN        
     SET @EndDate=NULL        
    END        
           
   DECLARE @MonthDuration INT=0        
   IF(@TargetHireDate IS NOT NULL AND @TargetEndDate IS NOT NULL)        
    BEGIN        
     SET @MonthDuration=DATEDIFF(Month,@TargetHireDate,@TargetEndDate)        
    END        
           
   --CHECK Department if not exist then insert for client        
   DECLARE @DepartmentID INT=NULL        
   SELECT @DepartmentID=DepartmentID FROM DepartmentMaster WHERE DepartmentDescription=@DepartmentName        
        
   IF(@DepartmentID=0 OR @DepartmentID IS NULL AND (@DepartmentName IS NOT NULL OR @DepartmentName<>''))        
    BEGIN       
     INSERT INTO DepartmentMaster(DepartmentName,DepartmentDescription,CompanyID,IsActive)        
     VALUES(@DepartmentName,@DepartmentName,1,1)        
        
     SET @DepartmentID=IDENT_CURRENT('DepartmentMaster');        
     IF(@isClient=1 AND @DepartmentID>0)        
      BEGIN        
       INSERT INTO DepartmentClientTxn(DepartmentID,ClientID,CreatedDate,CreatedBy,IsActive,DepartmentDescription)        
       VALUES(@DepartmentID,@ClientID,GETDATE(),@CreatedBy,1,@DepartmentName)        
      END        
    END        
           
   --GENERATE Requirement code          
   SELECT @RequirementCode=[dbo].[UDF_SC_GetJobRequisitionNumber](3,@ClientID)        
        
   -- hiring manager check if not exist then insert hiring manager        
   DECLARE @HiringManagerID INT=0        
        
   SELECT @HiringManagerID=ClientHiringManagerID FROM ClientHiringManagerMaster WITH(NOLOCK) WHERE Email=@HiringManagerEmail    AND  clientID=@ClientID     
        
   IF((@HiringManagerID=0 OR @HiringManagerID IS NULL) AND @isClient = 1 AND @HiringManagerName IS NOT NULL)        
    BEGIN        
     INSERT INTO ClientHiringManagerMaster(ClientHiringManagerName,ClientID,Email,CreatedBy,CreatedDate,CompanyID,IsActive)        
     VALUES(@HiringManagerName,@ClientID,@HiringManagerEmail,1,GETDATE(),@ParentCompanyID,1)        
     SET @HiringManagerID = IDENT_CURRENT('ClientHiringManagerMaster');        
    END          
      ELSE
		BEGIN
			UPDATE ClientHiringManagerMaster SET ISActive=1 WHERE ClientHiringManagerID=@HiringManagerID
		END     
   -- Primary Recuiter check if not exist then insert Primary Recuiter         
   DECLARE @PrimaryRecuiterID INT=0        
        
   SELECT @PrimaryRecuiterID=ClientHiringManagerID FROM ClientHiringManagerMaster WITH(NOLOCK) WHERE Email=@RecruiterEmail   AND  clientID=@ClientID          
        
   IF(( (@PrimaryRecuiterID=0 OR @PrimaryRecuiterID IS NULL) AND @PrimaryRecruiters IS NOT NULL) AND @isClient = 1)        
    BEGIN        
     INSERT INTO ClientHiringManagerMaster(ClientHiringManagerName,ClientID,Email,CreatedBy,CreatedDate,CompanyID,IsActive)        
     VALUES(@PrimaryRecruiters,@ClientID,@RecruiterEmail,1,GETDATE(),@ParentCompanyID,1)        
     SET @PrimaryRecuiterID = IDENT_CURRENT('ClientHiringManagerMaster');        
    END          
       ELSE
		BEGIN
			UPDATE ClientHiringManagerMaster SET ISActive=1 WHERE ClientHiringManagerID=@PrimaryRecuiterID
		END 
   --check requirement is for update or new        
   DECLARE @LastUpdatePreviousDate DATETIME=NULL        
   DECLARE @datediff int        
           
   SELECT @RequirementID=RequirementID,@LastUpdatePreviousDate=LastUpdateDate         
   FROM VmsXmlTxnRequirementTxn WITH(NOLOCK) WHERE IDValue=@IDValue        
   IF isnull(@RequirementID,0)=0   BEGIN    SELECT @RequirementID=RequirementID FROM RequirementMAster WHERE ClientjobCode=@IDValue       END                 
            
           
   SELECT @datediff=DATEDIFF(MINUTE,@LastUpdatePreviousDate,@LastUpdateDate)        
   IF @isJobTitle = 1 AND @isJobType = 1 AND @isClient = 1 --AND @isCategory = 1         
    BEGIN         
     IF EXISTS ( SELECT 1 FROM RequirementMaster WITH (nolock) WHERE RequirementID = @RequirementID )        
      BEGIN        
       IF(ISNULL(@datediff,1)>0)        
        BEGIN        
         SET @EmailSubject='Alert for Update Requirement'        
        
         INSERT INTO RequirementDescTxn(RequirementID,RequirementDescription)        
         VALUES(@RequirementID,@JobDescription)        
                 
         INSERT INTO RequirementEmailLog(RequirementID,IsInserted,IsMailSent,CreatedDate)        
         VALUES(@RequirementID,0,0,GETDATE())        
        
         UPDATE RequirementMaster        
           SET        
            JobTitleID = @JobTitleID        
            ,JobTypeID = @JobTypeID        
            ,ActualRequirement = @JobDescription        
            ,PositionsOpened=@NumberOfPostition        
            ,RequirementOpenDate=@StartDate        
            ,RequirementCloseTentativeDate=@EndDate        
            ,DepartmentID=@DepartmentID        
            ,RequirementDuration=@MonthDuration        
          WHERE RequirementID = @RequirementID;        
                   
         UPDATE  VmsXmlTxn SET NumberOfImportJob=ISNULL(NumberOfImportJob,0)+1 where VmsXmlTxnID= @VmsXmlTxnID        
        
                  
        
          END;        
       SET @ID = @RequirementID;        
             
                         END;        
                     ELSE        
                         BEGIN           
                             INSERT INTO RequirementMaster        
        (        
        RequirementCode        
        ,ClientJobCode        
        ,JobTitleID        
        ,JobTypeID        
        ,ClientID        
        ,CategoryID        
        ,IsRequirementOpenDateASAP        
        ,CreatedDate        
        ,IsRAR        
        ,IsVetsRequirement        
        ,ClientJobTitle        
        ,RequirementJobDescription         
        ,CompanyID        
        ,RequirementOpenDate        
        ,RequirementCloseTentativeDate        
        ,DepartmentID        
        ,PositionsOpened        
        ,RequirementDuration        
        ,ActualRequirement        
        ,DueDate        
        ,Slots        
                             )        
                             VALUES        
         (@RequirementCode,        
          @IdValue,        
          @JobTitleID,        
          @JobTypeID,        
          @ClientID,        
          @CategoryID,        
          0,        
          GETDATE(),        
          0,        
          0,        
          @JobTitle,        
          @JobDescription,        
          @CompanyID,        
          @StartDate,        
          @EndDate,        
          @DepartmentID,        
          @NumberOfPostition,        
          @MonthDuration,        
          @JobDescription,        
          @EndDate,        
          @Slots        
         );        
                             SET @ID = IDENT_CURRENT('RequirementMaster');        
                
        INSERT INTO RequirementVisa(VisaID,RequirementID,CompanyID)        
        VALUES(@VisaID,@ID,@CompanyID)        
        
        INSERT INTO RequirementEmailLog(RequirementID,IsInserted,IsMailSent,CreatedDate)        
        VALUES(@ID,1,0,GETDATE())        
        
        INSERT INTO RequirementSourceTxn(RequirementID,CreatedDate,SourceText)        
        VALUES(@ID,GETDATE(),'Workday')        
        
        UPDATE  VmsXmlTxn SET NumberOfImportJob=ISNULL(NumberOfImportJob,0)+1 where VmsXmlTxnID= @VmsXmlTxnID        
        
       INSERT INTO requirementstatustxn(StatusID,RequirementID,ModifiedStatusDate,CompanyID)        
       VALUES(@pipelineID,@ID,getdate(),@CompanyID)--default pipeleine        
               
       -- Client Category for requirement        
       INSERT INTO RequirementCategoryDetail(RequirementClientCategory,RequirementID,CreatedDate,CreatedBy,CompanyID)        
       VALUES(@Category,@ID,GETDATE(),@CreatedBy,@CompanyID)        
        
       -- requirement rate info        
       INSERT INTO RequirementRate(BillRateFromClient,PayRateToCandidate,PayRateTypeID,RequirementID,CompanyID        
        ,BillRateFromClientCurrencyID,PayRateToCandidateCurrencyID,MinPayRate,MaxPayRate,Comments)        
       VALUES(@BillRateFromClient,NULL,@PayRateTypeID,@ID,@CompanyID,@CurrencyID,@CurrencyID,@MinRate,@MaxRate,'')        
        
       --shift time info        
       INSERT INTO RequirementShiftTimings(        
        RequirementShiftTimingFrom        
        ,RequirementShiftTimingTo        
        ,RequirementHoursPerWeek        
        ,RequirementID        
        ,CompanyID        
        )        
       VALUES('09:00 AM','06:00 PM',@HoursPerWeek,@ID,@CompanyID)        
        
       INSERT INTO RequirementDates(RequirementID,CreatedDate,ModifiedDate,ReOpenDate,CompanyID)        
       VALUES(@ID,GETDATE(),GETDATE(),GETDATE(),@CompanyID)        
        
       --insert hiring manager for requirement if not exist        
       IF(@HiringManagerID=0)        
        BEGIN        
         INSERT INTO ClientHiringManagerMaster(ClientHiringManagerName,Email,ClientID,CompanyID,CreatedDate,IsActive)        
         VALUES(@HiringManagerName,@HiringManagerEmail,@ClientID,@ParentCompanyID,GETDATE(),1)        
         SET @HiringManagerID = IDENT_CURRENT('ClientHiringManagerMaster');        
        END        
       IF(@HiringManagerID>0)        
        BEGIN        
         INSERT INTO RequirementHiringManagerTxn(ClientHiringManagerID,RequirementID,CompanyID)        
         VALUES(@HiringManagerID,@ID,@CompanyID)        
        
                 
        END        
        
       declare @AmID int=0        
       select @AmID=AccountManagerID From clientHolding where clientID=@ClientID        
               
       INSERT INTO RequirementUSerTxn(RequirementID,RequirementManager,TeamLead,ResourceCoordinator,AccountManager,IsTLApproved,IsRCApproved,CompanyID)        
       VALUES(@ID,NULL,NULL,NULL,@AmID,1,1,@CompanyID)--change default isapproved        
               
      END             
                 END;        
             --Alter for New and Update Requirement        
    IF(@ID>0)        
    BEGIN        
     DECLARE @Email VARCHAR(255) = NULL;        
     DECLARE @EmailBody VARCHAR(MAX);        
     SELECT        
      @EmailBody = EmailAlertText        
     FROM emailalertsTemplate        
     WHERE EmailAlertType = 1;        
     SELECT        
      @EmailBody = REPLACE(@EmailBody, '#RequirementID#', RM.RequirementID)        
        ,@EmailBody = REPLACE(@EmailBody, '#RequirementCode#', RM.RequirementCode)        
        ,@EmailBody = REPLACE(@EmailBody, '#ClientName#', CM.ClientName)        
        ,@EmailBody = REPLACE(@EmailBody, '#JobTitleText#', JTM.JobTitleText)        
        ,@EmailBody = REPLACE(@EmailBody, '#JobLocation#', AD.CityName + ',' + AD.StateShortName + ',' + AD.ZIPCode)        
        ,@EmailBody = REPLACE(@EmailBody, '#AccountManager#', AM.DisplayUserName)        
        ,@EmailBody = REPLACE(@EmailBody, '#TeamLead#', ISNULL(TL.DisplayUserName, ''))        
        ,@Email = FM.email        
     FROM RequirementMaster RM WITH (NOLOCK)        
     INNER JOIN ClientMaster CM WITH (NOLOCK)        
      ON CM.ClientID = RM.ClientID        
     INNER JOIN JobTitleMaster JTM WITH (NOLOCK)        
      ON JTM.JobTitleID = RM.JobTitleID        
     INNER JOIN RequirementLocation RL WITH (NOLOCK)        
      ON RL.RequirementID = RM.RequirementID        
     INNER JOIN vw_AddressDetail AD WITH (NOLOCK)        
      ON AD.AddressID = RL.AddressID        
     LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK)        
      ON RUT.RequirementID = RM.RequirementID        
     INNER JOIN UserMaster AM WITH (NOLOCK)        
      ON AM.UserID = RUT.AccountManager        
     LEFT JOIN UserMaster TL WITH (NOLOCK)        
      ON TL.UserID = RUT.TeamLead        
     INNER JOIN UserAlerts UA WITH (NOLOCK)        
      ON UA.StateID = AD.StateID --LEFT JOIN UserCompanyTxn UCT WITH (nolock) ON uct.UserID = UA.UserID        
     LEFT JOIN FromEmailMaster FM WITH (NOLOCK)        
      ON FM.UserID = UA.UserID        
       AND FM.IsActive = 1        
     WHERE RM.RequirementID = @ID;        
     IF (@Email IS NOT NULL)        
      BEGIN        
       DECLARE @EmailNotificationToUserID INT;        
       EXEC usp_IU_EmailNotificationToUser @EmailTo = @Email        
                  ,@EmailBCC = NULL        
                  ,@EmailCC = NULL        
                  ,@EmailSubject = @EmailSubject        
                  ,@EmailBody = @EmailBody        
                  ,@FromEmailID = 1        
                  ,@SenderUserID = @CreatedBy        
                  ,@ID = @EmailNotificationToUserID OUTPUT;        
      END;        
            
    END;        
            
    IF(@ID>0)        
    BEGIN        
             
     DECLARE @CountryShortName VARCHAR(50)='US'        
           
     IF(@CountryName IS NULL)        
      BEGIN        
       SET @CountryName='United States of America'        
      END           
           
     IF(@CountryName='United States of America')        
      BEGIN        
       SET @CountryShortName='US'        
END        
     ELSE IF(@CountryName='United Kingdom')        
      BEGIN        
       SET @CountryShortName='UK'        
      END        
     ELSE IF(@CountryName='Ireland')        
      BEGIN        
       SET @CountryShortName='IE'        
      END        
     ELSE IF(@CountryName='Costa Rica')        
      BEGIN        
       SET @CountryShortName='CR'        
      END        
        
     IF NOT EXISTS(SELECT 1 FROM RequirementHiringManagerTxn WITH(NOLOCK)        
      WHERE RequirementID=@ID AND  ClientHiringManagerID=@HiringManagerID)        
       BEGIN        
        INSERT INTO RequirementHiringManagerTxn(ClientHiringManagerID,RequirementID,CompanyID)        
         VALUES(@HiringManagerID,@ID,@CompanyID)        
       END        
     IF NOT EXISTS(SELECT 1 FROM RequirementPointOfContatTxn WITH(NOLOCK)        
      WHERE RequirementID=@ID AND  ClientHiringManagerID=@PrimaryRecuiterID) AND @PrimaryRecuiterID>0        
       BEGIN        
        INSERT INTO RequirementPointOfContatTxn(ClientHiringManagerID,RequirementID,ModifiedDate)        
         VALUES(@PrimaryRecuiterID,@ID,GETDATE())        
       END        
     --ELSE IF(@HiringManagerID>0 AND  NOT EXISTS(SELECT 1 FROM RequirementPointOfContatTxn WITH(NOLOCK)        
     -- WHERE RequirementID=@ID AND  ClientHiringManagerID=@HiringManagerID))        
     --  BEGIN        
     --   INSERT INTO RequirementPointOfContatTxn(ClientHiringManagerID,RequirementID,ModifiedDate)        
     --    VALUES(@HiringManagerID,@ID,GETDATE())        
     --  END        
     IF (LEN(@ZIPCode)!=5 AND LEN(@ZIPCode)>0)        
      BEGIN        
       DECLARE @Len int        
               
       SET @Len=5-LEN(@ZIPCode)        
       SET @ZIPCode=concat(REPLICATE('0', @Len),@ZIPCode);        
        
      END        
        
     IF(@ZIPCodeID = 0)        
      BEGIN        
       SELECT TOP 1 @ZIPCodeID = zipcodeid        
       FROM vw_SC_ZIPCodeMasterDetail        
       WHERE zipcode = RTRIM(LTRIM(@ZIPCode))        
       AND CityName=@CityName               
      END;        
        
     --IF(@ZIPCodeID=0)        
     -- BEGIN        
     --  SELECT @CityID=CityID FROM CityMaster CM        
     --  INNER JOIN StateMAster SM ON SM.StateId=CM.StateID        
     --  WHERE CityName=@CityName AND StateName=@StateName        
     --  IF(@CityID>0)        
     --   BEGIN        
     --    INSERT INTO ZIPCodeMaster(ZIPCode,CityID)        
     --    VALUES(RTRIM(LTRIM(@ZIPCode)),@CityID)        
     --    SET @ZIPCodeID = IDENT_CURRENT('ZIPCodeMaster');        
     --   END        
     -- END        
        
     IF (@CityID IS NULL OR @CityID = 0) AND @ZIPCodeID <> 0        
      BEGIN        
       SET @CityID = (SELECT TOP 1 CityID FROM ZipCodeMaster WITH (nolock)        
       WHERE ZIPCodeID = @ZIPCodeID);        
      END        
        
     IF (@CountryID IS NULL OR @CountryID = 0) AND @ZIPCodeID <> 0        
      BEGIN        
       SET @CountryID = (SELECT TOP 1 SM.CountryID FROM ZipCodeMaster ZM WITH (nolock)         
        INNER JOIN CityMaster CM WITH (NOLOCK) ON ZM.CityID=CM.CityID        
        INNER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID=CM.StateID        
        WHERE ZIPCodeID = @ZIPCodeID)        
      END        
                     
     IF EXISTS (SELECT 1 FROM RequirementLocation WITH (NOLOCK) WHERE RequirementID = @ID)        
       BEGIN        
       SELECT @AddressID=AddressID  FROM RequirementLocation WITH (NOLOCK) WHERE RequirementID = @ID        
      END        
     IF(@ZIPCodeID=0 AND @AddressLine IS NOT NULL)        
      BEGIN        
       SET @ZIPCodeID=NULL;        
        
       IF(@AddressID = 0 OR NOT EXISTS(SELECT 1 FROM [AddressMaster] WITH (NOLOCK) WHERE AddressID = @AddressID))         
        BEGIN        
          INSERT INTO [dbo].[AddressMaster]        
          ([address1],        
           [address2],        
           [zipcodeid],        
           [CompanyID],        
           [CountryID],        
           [CityID]        
          )        
          VALUES        
          (RTRIM(LTRIM(@AddressLine)),        
           NULL,        
           @ZIPCodeID,        
           @CompanyID,        
           @CountryID,        
           @CityID        
          );        
          SET @AddressID = IDENT_CURRENT('AddressMaster');        
          IF NOT EXISTS (SELECT 1 FROM RequirementLocation WITH (NOLOCK) WHERE RequirementID = @RequirementID and AddressID = @AddressID)        
           BEGIN        
           INSERT INTO  RequirementLocation(AddressID,RequirementID)        
           VALUES(@AddressID,@ID)        
          END        
        END        
       ELSE        
        BEGIN        
          UPDATE [dbo].[AddressMaster]        
            SET        
             [address1] = RTRIM(LTRIM(@AddressLine)),        
             --[address2] = RTRIM(LTRIM(@Address2)),        
             [zipcodeid] = @ZIPCodeID,        
             [CompanyID] = @CompanyID,        
             [CountryID] = @CountryID,        
             [CityID] = @CityID        
          WHERE addressid = @AddressID;        
                  
        END;        
      END        
        
                    IF(@ZIPCodeID>0 )        
      BEGIN        
       IF(@AddressID = 0 OR NOT EXISTS(SELECT 1 FROM [AddressMaster] WITH (NOLOCK) WHERE AddressID = @AddressID))         
        BEGIN        
          INSERT INTO [dbo].[AddressMaster]        
          ([address1],        
           [address2],        
           [zipcodeid],        
           [CompanyID],        
           [CountryID],        
           [CityID]        
          )        
          VALUES        
          (RTRIM(LTRIM(@AddressLine)),        
           NULL,        
           @ZIPCodeID,        
           @CompanyID,        
           @CountryID,        
           @CityID        
          );        
          SET @AddressID = IDENT_CURRENT('AddressMaster');        
          IF NOT EXISTS (SELECT 1 FROM RequirementLocation WITH (NOLOCK) WHERE RequirementID = @RequirementID and AddressID = @AddressID)        
           BEGIN        
           INSERT INTO  RequirementLocation(AddressID,RequirementID)        
           VALUES(@AddressID,@ID)        
          END        
        END        
       ELSE        
        BEGIN        
          UPDATE [dbo].[AddressMaster]        
            SET        
             [address1] = RTRIM(LTRIM(@AddressLine)),        
             --[address2] = RTRIM(LTRIM(@Address2)),        
             [zipcodeid] = @ZIPCodeID,        
             [CompanyID] = @CompanyID,        
             [CountryID] = @CountryID,        
             [CityID] = @CityID        
          WHERE addressid = @AddressID;        
                  
        END;        
      END;        
    END        
        
    IF NOT EXISTS(SELECT 1 FROM  VmsXmlTxnRequirementTxn WITH(NOLOCK) WHERE IDValue=@IDValue) AND @ID>0        
    BEGIN        
     INSERT INTO VmsXmlTxnRequirementTxn(VmsXmlTxnID,RequirementID,IDValue,LastUpdateDate)        
     VALUES(@VmsXmlTxnID,@ID,@IDValue,@LastUpdateDate)        
    END        
   ELSE        
    BEGIN        
     UPDATE VmsXmlTxnRequirementTxn SET LastUpdateDate=@LastUpdateDate WHERE IDValue=@IDValue AND RequirementID=@ID        
    END        
   select @ID        
         END TRY        
         BEGIN CATCH        
             EXEC dbo.uspErrorHandling;        
         END CATCH;        
     END;

GO

