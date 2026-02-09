
  
CREATE PROCEDURE [Usp_SC_FieldGlassJobPostings]                 
-- =============================================                 
-- Author  : Haresh Kyada               
-- Create date : 29-AUG-2024                 
-- Description : FGVMS job imports                 
           
-- =============================================                 
 @JobPostingID VARCHAR(255),  
    @JobPostingTitle VARCHAR(255) = NULL,  
    @JobPostingCreateDate DATETIME = NULL,  
    @Currency VARCHAR(50) = NULL,  
    @Mandatory VARCHAR(500) = NULL,  
    @MustHave VARCHAR(500) = NULL,  
    @NiceToHave VARCHAR(500) = NULL,  
    @Qualification VARCHAR(500) = NULL,  
    @CostCenterCode VARCHAR(50) = NULL,  
    @Buyer VARCHAR(255) = NULL,  
    @BuyerCode VARCHAR(50) = NULL,  
    @HoursPerWeek DECIMAL(9,2) = NULL,  
    @PositionsRequested INT = NULL,  
    @MaximumSubmissionsPerSupplier INT = NULL,  
    @Address1 VARCHAR(255) = NULL,  
    @Address2 VARCHAR(255) = NULL,  
    @City VARCHAR(100) = NULL,  
    @Country VARCHAR(100) = NULL,  
    @State VARCHAR(100) = NULL,  
    @ZIPCode VARCHAR(20) = NULL,  
    @JobType VARCHAR(100) = NULL,  
    @JobPostingCoordinatorEmail VARCHAR(255) = NULL,  
    @JobPostingStartDate DATETIME = NULL,  
    @JobPostingEndDate DATETIME = NULL,  
    @FirstJobPostingClosedDate DATETIME = NULL,  
    @Description NVARCHAR(MAX) = NULL,  
    @JobCode VARCHAR(100) = NULL,  
    @BusinessUnit VARCHAR(100) = NULL,  
    @JobPostingStatus VARCHAR(100) = NULL,  
    @JobPostingOwner VARCHAR(255) = NULL,  
    @EditedOn DATETIME = NULL,  
    @Rejected VARCHAR(50) = NULL,  
 @Category VARCHAR(255) =NULL,  
 @BillRate VARCHAR(50) =NULL,  
 @JobPostingSubmitDate DATETIME = NULL,  
    @SupplierComment VARCHAR(MAX)  
AS                 
   BEGIN                 
  BEGIN TRY     
  DECLARE @ID INT=0  
  DECLARE @NewID INT=0  
        DECLARE @CompanyID INT=1  
  DECLARE @CreatedBy INT=55  
    
        DECLARE @CurrencyID INT=1 -- set in production - 1  
  
        -- Check if a job posting with the given JobPostingID already exists  
  IF NOT EXISTS (SELECT 1 FROM FieldGlassJobPostings WITH(NOLOCK) WHERE JobPostingID = @JobPostingID)  
  BEGIN  
    -- Insert a new job posting  
        INSERT INTO FieldGlassJobPostings (  
            JobPostingID,  
            JobPostingTitle,  
            JobPostingCreateDate,  
            Currency,  
            Mandatory,  
            MustHave,  
            NiceToHave,  
            Qualification,  
            CostCenterCode,  
            Buyer,  
            BuyerCode,  
            HoursPerWeek,  
            PositionsRequested,  
            MaximumSubmissionsPerSupplier,  
            Address1,  
            Address2,  
            City,  
            Country,  
            State,  
            ZIPCode,  
            JobType,  
            JobPostingCoordinatorEmail,  
            JobPostingStartDate,  
            JobPostingEndDate,  
            FirstJobPostingClosedDate,  
            Description,  
            JobCode,  
            BusinessUnit,  
            JobPostingStatus,  
            JobPostingOwner,  
            EditedOn,  
            Rejected,  
		   Category,  
		   BillRate,  
		   JobPostingSubmitDate,  
            SupplierComment  
        ) VALUES (  
            @JobPostingID,  
            @JobPostingTitle,  
            @JobPostingCreateDate,  
            @Currency,  
            @Mandatory,  
            @MustHave,  
            @NiceToHave,  
            @Qualification,  
            @CostCenterCode,  
            @Buyer,  
            @BuyerCode,  
            @HoursPerWeek,  
            @PositionsRequested,  
            @MaximumSubmissionsPerSupplier,  
            @Address1,  
            @Address2,  
            @City,  
            @Country,  
            @State,  
            CASE WHEN LEN(@ZIPCode)=4 THEN CONCAT('0',@Zipcode) ELSE @Zipcode END,  
            @JobType,  
            @JobPostingCoordinatorEmail,  
            @JobPostingStartDate,  
            @JobPostingEndDate,  
            @FirstJobPostingClosedDate,  
            @Description,  
            @JobCode,  
            @BusinessUnit,  
            @JobPostingStatus,  
            @JobPostingOwner,  
            @EditedOn,  
            @Rejected,  
   @Category,  
   @BillRate,  
   @JobPostingSubmitDate,  
            @SupplierComment  
        );  
   SET @NewID  = IDENT_CURRENT('FieldGlassJobPostings');    
   SELECT @NewID  
  END  
  ELSE  
   BEGIN  
    -- Update the existing job posting  
   UPDATE FieldGlassJobPostings  
   SET  
    JobPostingTitle = @JobPostingTitle,  
    JobPostingCreateDate = @JobPostingCreateDate,  
    Currency = @Currency,  
    Mandatory = @Mandatory,  
    MustHave = @MustHave,  
    NiceToHave = @NiceToHave,  
    Qualification = @Qualification,  
    CostCenterCode = @CostCenterCode,  
    Buyer = @Buyer,  
    BuyerCode = @BuyerCode,  
    HoursPerWeek = @HoursPerWeek,  
    PositionsRequested = @PositionsRequested,  
    MaximumSubmissionsPerSupplier = @MaximumSubmissionsPerSupplier,  
    Address1 = @Address1,  
    Address2 = @Address2,  
    City = @City,  
    Country = @Country,  
    State = @State,  
    ZIPCode = CASE WHEN LEN(@ZIPCode)=4 THEN CONCAT('0',@Zipcode) ELSE @Zipcode END,  
    JobType = @JobType,  
    JobPostingCoordinatorEmail = @JobPostingCoordinatorEmail,  
    JobPostingStartDate = @JobPostingStartDate,  
    JobPostingEndDate = @JobPostingEndDate,  
    FirstJobPostingClosedDate = @FirstJobPostingClosedDate,  
    Description = @Description,  
    JobCode = @JobCode,  
    BusinessUnit = @BusinessUnit,  
    JobPostingStatus = @JobPostingStatus,  
    JobPostingOwner = @JobPostingOwner,  
    EditedOn = @EditedOn,  
    Rejected = @Rejected,  
    ModifiedDate=GETDATE()  
    ,BillRate=@BillRate  
    ,JobPostingSubmitDate=@JobPostingSubmitDate  
                ,SupplierComment=@SupplierComment  
   WHERE JobPostingID = @JobPostingID;  
   END  
  
  DECLARE @RequirementID INT=0  
  SELECT @RequirementID=RequirementID FROM requirementMaster WITH(NOLOCK)   
   WHERE LTRIM(RTRIM(clientjobcode))=@JobPostingID  
        IF(@RequirementID>0)  
            BEGIN  
    DECLARE  @RequirementCommentID INT=0  
    SELECT @RequirementCommentID=RequirementCommentID   
    FROM RequirementComment WITH(NOLOCK)  
     WHERE RequirementID=@RequirementID  
     AND Comment=@SupplierComment  
    --IF(@RequirementCommentID=0)  
    -- BEGIN  
    --              INSERT INTO RequirementComment(requirementID,Comment,CompanyID,UserID)  
    --  select @RequirementID,@SupplierComment,@CompanyID,@CreatedBy  
    -- END  
            END  
  
  IF(@RequirementID=0)  
   BEGIN  
    DECLARE @isJobTitle BIT= 0, @isJobType BIT= 0, @isClient BIT= 0, @isCategory BIT= 0;      
      
  
    DECLARE @EmailSubject varchar(200)='Alert for New Requirement'  
    DECLARE @EmailBcc varchar(200)=''  
    DECLARE @DepartmentID INT=null  
    DECLARE @JobTitleID INT=0  
    DECLARE @JobTypeID INT=1  
    DECLARE @ClientID  INT=0  
    DECLARE @IsDisplayOnRangamSite bit=1  
    DECLARE @FLSAClassificationID  INT=2 -- non-exempt  
    DECLARE @ContractTypeID  INT=2 -- non-exempt  
    DECLARE @CategoryID INT=0 -- Others  
    DECLARE @RequirementCode VARCHAR(50)=NULL  
    DECLARE @MonthDuration VARCHAR(20)=NULL  
    DECLARE @AddressID INT=0  
    DECLARE @CountryID INT=0  
    DECLARE @ZipcodeID INT=0  
    DECLARE @CityID INT=0  
     
    DECLARE @VisaID INT=13 --US Citizen  
    DECLARE @Slots INT=@MaximumSubmissionsPerSupplier  
    DECLARE @BillRateFromClient DECIMAL(9,2)=0.00  
    --FIND Client ID From Configuration  
    SELECT @CategoryID=CategoryID FROM CategoryMaster WITH(NOLOCK)  
    WHERE LOWER(CategoryName)=LOWER(@Category)  
      
    DECLARE @RequirementDuration VARCHAR(100)=NULL  
  
    SELECT @EmailBcc=KeyValue FROM AppConfig WITH(NOLOCK)  
    WHERE KeyText='Requirement.Fieldglass.BCC' AND CompanyID=@CompanyID  
  
    SELECT  @ContractTypeID=KeyValue FROM AppConfig WITH(NOLOCK)  
    WHERE KeyText='ContractType.W2' AND CompanyID=@CompanyID  
      
    IF(@CategoryID=0)  
     BEGIN  
      SELECT  @CategoryID=KeyValue FROM AppConfig WITH(NOLOCK)  
      WHERE KeyText='Requirement.ClientCategory' AND CompanyID=@CompanyID  
     END      
  
    SELECT @ClientID=ClientID FROM ClientMaster WITH(NOLOCK)   
     WHERE ShortName=@BuyerCode and IsActive = 1      
  
    IF EXISTS ( SELECT 1 FROM JobTitleMaster WITH(NOLOCK) WHERE JobTitleText = @JobPostingTitle)  
     BEGIN  
      SELECT @JobTitleID=JobTitleID FROM JobTitleMaster WITH(NOLOCK) WHERE JobTitleText = @JobPostingTitle  
     END  
    ELSE  
     BEGIN  
      INSERT INTO JobTitleMaster(JobTitleText,CompanyID)  
      VALUES(@JobPostingTitle,@CompanyID)  
      SET @JobTitleID= IDENT_CURRENT('JobTitleMaster');  
     END  
    IF(@JobTitleID>0)  
     BEGIN  
      SET @isJobTitle = 1;  
     END;  
      
    DECLARE @PayRateTypeID INT=1 --weekly  
    DECLARE @TimeSheetEntryID INT=1 --VMS  
    --GENERATE Requirement code    
      
    IF @isJobTitle = 1 AND @JobTypeID>0 AND @ClientID >0 --AND @isCategory = 1   
     BEGIN               
      SELECT @RequirementCode='RCI-'+@BuyerCode+'-'+LTRIM(RTRIM(STR(CAST(RIGHT(@JobPostingID, 8) AS INT))))  
       where ISNUMERIC(RIGHT(@JobPostingID, 8)) = 1;  
  
       IF(@RequirementCode IS NULL)  
       BEGIN  
        SET @RequirementCode=[dbo].[UDF_SC_GetJobRequisitionNumber](3,@ClientID)  
       END  
       DECLARE @Duration INT=0  
        SELECT @Duration=DATEDIFF(MONTH, @JobPostingStartDate,  
          @JobPostingEndDate);  
        IF(@Duration>0)  
        BEGIN  
         SET @RequirementDuration=LTRIM(RTRIM(STR(@Duration)))+' Months'  
        END  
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
        ,ActualRequirement  
        ,DueDate  
        ,Slots  
        ,IsDisplayOnRangamSite  
        ,FLSAClassificationID  
        ,RequirementDuration  
        ,TimeSheetEntryID  
        ,CreatedBy  , ModifiedBy,   ModifiedDate                )  
                             VALUES  
         (@RequirementCode,  
          @JobPostingID,  
          @JobTitleID,  
          @JobTypeID,  
          @ClientID,  
          @CategoryID,  
          0,  
          GETDATE(),  
          0,  
          0,  
          @JobPostingTitle,  
          @Description,  
          @CompanyID,  
          @JobPostingStartDate,  
          @JobPostingEndDate,  
          @DepartmentID,  
          @PositionsRequested,  
          @Description,  
          @JobPostingEndDate,  
          @Slots,  
          @IsDisplayOnRangamSite,  
          @FLSAClassificationID,  
          @RequirementDuration  
          ,@TimeSheetEntryID  
          ,@CreatedBy,@CreatedBy, GETDATE());  
                             SET @RequirementID = IDENT_CURRENT('RequirementMaster');  
        IF(@RequirementID>0)  
        BEGIN  
         IF(@ContractTypeID>0 AND EXISTS (SELECT 1 FROM ContractTypeMaster WITH(NOLOCK)  
          WHERE ContractTypeID=@ContractTypeID))  
          BEGIN  
           INSERT INTO RequirementContractTypeTxn(ContractTypeID,RequirementID,CompanyID)    
           SELECT  @ContractTypeID,@RequirementID,@CompanyID    
          END  
         IF(@VisaID>0 AND EXISTS (SELECT 1 FROM Visamaster WITH(NOLOCK) WHERE VisaID=@visaID))  
          BEGIN           
           INSERT INTO RequirementVisa(VisaID,RequirementID,CompanyID)  
           VALUES(@VisaID,@RequirementID,@CompanyID)  
          END  
         
         INSERT INTO RequirementSourceTxn(RequirementID,CreatedDate,SourceText)  
         VALUES(@RequirementID,GETDATE(),'Fieldglass')  
                 
         INSERT INTO requirementstatustxn(StatusID,RequirementID,ModifiedStatusDate,CompanyID)  
         VALUES(1,@RequirementID,getdate(),@CompanyID)--default pipeleine  
         
         -- Client Category for requirement  
         INSERT INTO RequirementCategoryDetail(RequirementClientCategory,RequirementID,CreatedDate,CreatedBy,CompanyID)  
         VALUES(@Category,@RequirementID,GETDATE(),@CreatedBy,@CompanyID)  
  
         -- --requirement rate info  
         INSERT INTO RequirementRate(BillRateFromClient,PayRateToCandidate,PayRateTypeID,RequirementID,CompanyID  
          ,BillRateFromClientCurrencyID,PayRateToCandidateCurrencyID,MinPayRate,MaxPayRate)  
         VALUES(@BillRate,@BillRate,@PayRateTypeID,@RequirementID,@CompanyID,@CurrencyID,@CurrencyID,@BillRate,@BillRate)  
  
         --shift time info  
         INSERT INTO RequirementShiftTimings(  
          RequirementShiftTimingFrom  
          ,RequirementShiftTimingTo  
          ,RequirementHoursPerWeek  
          ,RequirementID  
          ,CompanyID  
          )  
         VALUES('09:00 AM','06:00 PM',@HoursPerWeek,@RequirementID,@CompanyID)  
  
         INSERT INTO RequirementDates(RequirementID,CreatedDate,ModifiedDate,ReOpenDate,CompanyID)  
         VALUES(@RequirementID,GETDATE(),GETDATE(),GETDATE(),@CompanyID)  
         
         declare @AmID int=0  
         select @AmID=AccountManagerID From clientHolding where clientID=@ClientID  
         
         INSERT INTO RequirementUserTxn(RequirementID,RequirementManager,TeamLead,ResourceCoordinator,AccountManager,IsTLApproved,IsRCApproved,CompanyID,SDMID,DSDID)  
         SELECT top 1 @RequirementID,NULL,TeamLeadID,ResourceCoordinatorID,AccountManagerID,0,0,@CompanyID,SDMID,NULL  
         From clientHolding where clientID=@ClientID  AND CompanyID=@CompanyID
         --VALUES(@RequirementID,NULL,NULL,NULL,@AmID,0,0,@CompanyID)--change default isapproved  
           
         INSERT INTO RequirementStatusCommentTxn(requirementID,statusID,Comment,CompanyID,createdBy)  
         SELECT @RequirementID,1,'Auto-generated from Fieldglass',@CompanyID,@CreatedBy  
         --                           INSERT INTO RequirementComment(requirementID,Comment,CompanyID,UserID)  
         --SELECT @RequirementID,@SupplierComment,@CompanyID,@CreatedBy  
           
       END  
                 END;  
  
     IF(@RequirementID>0)  
     BEGIN  
         
      --- Requirement Location  
        
       IF(@ZIPCodeID = 0)  
        BEGIN    
         SELECT TOP 1 @ZIPCodeID = ZIPCodeID,@CountryID=CountryID FROM  [dbo].[vw_SC_ZIPCodeMasterDetail]  
         WHERE  ZIPCode = RTRIM(LTRIM(@ZIPCode))  
          AND CityName=@City  
          AND StateName=@State            
        END  
       SELECT TOP 1 @CountryID=CountryID FROM  CountryMAster WITH(NOLOCK)  
       where CountryShortName=CASE WHEN @Country='USA' THEN 'US' ELSE @Country END  
    
       IF(@CountryID>0)  
        BEGIN  
         UPDATE RequirementMaster SET CountryID=@CountryID WHERE RequirementID = @RequirementID   
        END  
       --SET AddressID for requirement  
       SELECT @AddressID=AddressID  FROM RequirementLocation WITH (NOLOCK) WHERE RequirementID = @RequirementID       
   
       IF(@ZIPCodeID > 0)   
        BEGIN    
         IF NOT EXISTS (SELECT 1 FROM RequirementLocation WITH (NOLOCK)   
          WHERE RequirementID = @RequirementID)  
           BEGIN  
           INSERT INTO [dbo].[AddressMaster](Address1,Address2,ZIPCodeID,CompanyID)  
            VALUES ( RTRIM(LTRIM(@Address1)),RTRIM(LTRIM(@Address2)),@ZIPCodeID,@CompanyID)   
  
           SET @AddressID=IDENT_CURRENT('AddressMaster')   
           IF @AddressID > 0   
            BEGIN  
             INSERT INTO  RequirementLocation(AddressID,RequirementID,CompanyID )  
             VALUES(@AddressID,@RequirementID,@CompanyID )  
            END   
           END  
         ELSE  
          BEGIN  
           UPDATE [dbo].[AddressMaster]   
            SET Address1 = RTRIM(LTRIM(@Address1))   
             ,Address2 = RTRIM(LTRIM(@Address2))   
             ,ZIPCodeID = @ZIPCodeID  
             ,CompanyID=@CompanyID  
            WHERE  AddressID = @AddressID        
          END  
        END  
  
  
          
        DECLARE @Email VARCHAR(255)=NULL    
        DECLARE @EmailBody VARCHAR(MAX)    
       
        SELECT @EmailBody=EmailAlertText FROM emailalertsTemplate WITH(NOLOCK) WHERE EmailAlertType=1    
        SELECT     
         @EmailBody=REPLACE(@EmailBody,'#RequirementID#',ISNULL(CAST(RM.RequirementID as varchar(50)),'')),    
         @EmailBody=REPLACE(@EmailBody,'#RequirementCode#',ISNULL(RM.RequirementCode,'')),    
         @EmailBody=REPLACE(@EmailBody,'#ClientName#',ISNULL(CM.ClientName,'')),    
         @EmailBody=REPLACE(@EmailBody,'#JobTitleText#',ISNULL(JTM.JobTitleText,'')),    
         @EmailBody=REPLACE(@EmailBody,'#JobLocation#',CONCAT(ISNULL(AD.CityName,'') , ',',ISNULL(AD.StateShortName,' '),',',ISNULL(AD.ZIPCode,''))),    
         @EmailBody=REPLACE(@EmailBody,'#AccountManager#',ISNULL(AM.DisplayUserName,'')),    
         @EmailBody=REPLACE(@EmailBody,'#TeamLead#',ISNULL(TL.DisplayUserName,''))    
         ,@Email=fm.email   
        FROM RequirementMaster RM WITH(NOLOCK)     
          INNER JOIN ClientMaster CM WITH(NOLOCK)     
        on cm.ClientID=rm.ClientID    
          LEFT JOIN JobTitleMaster JTM WITH(NOLOCK)    
        on jtm.JobTitleID=RM.JobTitleID    
          LEFT JOIN  RequirementLocation RL WITH(NOLOCK)    
        on rl.RequirementID=RM.RequirementID    
          LEFT JOIN  Beta_vw_AddressDetail AD WITH(NOLOCK)     
        on ad.AddressID=RL.AddressID    
          LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK)    
        on RUT.RequirementID=RM.RequirementID    
          INNER JOIN  UserMaster AM WITH(NOLOCK)     
        on AM.UserID=RUT.AccountManager    
          LEFT JOIN UserMaster TL WITH(NOLOCK)     
        on TL.UserID=RUT.TeamLead             
          LEFT JOIN UserCompanyTxn UCT WITH(NOLOCK)    
        on uct.UserID=AM.UserID and uct.ClientAccountTypeID=1    
          LEFT JOIN FromEmailMaster FM WITH(NOLOCK)    
        on fm.FromEmailID=uct.FromEmailID      
          where RM.RequirementID=@RequirementID         
         
       SELECT  @Email = KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='RCI.SRM.EmailTo' AND CompanyID=@CompanyID  
       
       IF(@Email IS NOT NULL)    
        BEGIN    
  
         DECLARE @EmailNotificationToUserID INT    
           EXEC Beta_usp_IU_EmailNotificationToUser     
            @EmailTo=@Email,    
            @EmailBCC =@EmailBcc,    
            @EmailCC =NULL,    
            @EmailSubject ='Alerts for new requirement import from Fieldglass.',    
            @EmailBody =@EmailBody,    
            @FromEmailID =1,    
            @SenderUserID=@CreatedBy,    
            @CompanyID=@CompanyID,    
            @ID = @EmailNotificationToUserID OUTPUT    
         
        END    
     END  
   END  
  END TRY                 
   BEGIN CATCH                 
    EXEC dbo.Usperrorhandling;                 
   END CATCH;                 
     END;

GO

