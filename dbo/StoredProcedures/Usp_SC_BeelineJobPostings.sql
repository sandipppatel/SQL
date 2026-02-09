
CREATE PROCEDURE [dbo].[Usp_SC_BeelineJobPostings]                 
-- =============================================                 
-- Author  : Haresh Kyada               
-- Create date : 02/24/2025                
-- Description : The stored procedure is designed to either insert a new Beeline job posting into a SQL Server database or   update an existing one based on the provided JobPostingId. It handles job posting details such as the title, description,  location, start date, end date, client name, and supplier name. The procedure includes logic for checking if the job posting already exists in the JobPostings table using the JobPostingId. If the job posting exists, it performs an update; if it doesnt, it inserts a new record.              
           
-- =============================================                 
@JobUid VARCHAR(255) = NULL,  
@JobTitle VARCHAR(255) = NULL,  
@JobDescription VARCHAR(MAX) = NULL,  
@JobType VARCHAR(255) = NULL,  
@StartDate  DATETIME = NULL,  
@EndDate DATETIME = NULL,  
@JobLocation  VARCHAR(500) = NULL,
@ClientJobcode  VARCHAR(250) = NULL,
@ClientName  VARCHAR(250) = NULL,
@ClientUID  VARCHAR(250) = NULL,
@Currancy  VARCHAR(250) = NULL,
@CreatedDate DATETIME = NULL,  
@ModifiedDate DATETIME = NULL,  
@BillRate DECIMAL(9,2) = NULL,  
@PayRate DECIMAL(9,2) = NULL,  
@PayRateTypeText VARCHAR(250) = NULL,
@Duration INT = NULL,  
@Position INT = NULL,  
@IsRemote BIT=0,
@RequirementShiftTimingFrom VARCHAR(50) = NULL,  
@RequirementShiftTimingTo VARCHAR(50) = NULL,  
@RequirementHoursPerWeek DECIMAL(9,2) = NULL,  
@TimeZoneCode VARCHAR(50) = NULL,
@ClientJobTitle VARCHAR(250) = NULL,
@ExpiryDate  DATETIME = NULL,
@ClientUpdate VARCHAR(250) = NULL,
@CostCenterNumber VARCHAR(100) = NULL,
@Address1 VARCHAR(250) = NULL,
@Address2 VARCHAR(250) = NULL,
@CityName VARCHAR(100) = NULL,
@StateShortCode VARCHAR(20) = NULL,
@Zipcode VARCHAR(50) = NULL,
@CountryShortCode VARCHAR(20) = NULL,
@PayRateMinimum DECIMAL(9,2) = NULL,  
@PayRateMaximum   DECIMAL(9,2) = NULL,
@JsonData NVARCHAR(MAX)=null
AS                 
   BEGIN                 
	BEGIN TRY     
		DECLARE @ID INT=0  
		DECLARE @NewID INT=0  
        DECLARE @CompanyID INT=1  
		DECLARE @CreatedBy INT=55  
    
        DECLARE @CurrencyID INT=1 -- set in production - 1  
  
     
  

  DECLARE @RequirementID INT=0  
  SELECT @RequirementID=RequirementID FROM requirementMaster WITH(NOLOCK)   
   WHERE LTRIM(RTRIM(clientjobcode))=@ClientJobcode  
       
  
  IF(@RequirementID=0 AND NOT EXISTS(select 1 FROM BeelineJobPostings WITH(NOLOCK) WHERE JobUid=@jobUID)) 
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
    DECLARE @Slots INT=0  
    DECLARE @BillRateFromClient DECIMAL(9,2)=0.00  
         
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
  
    SELECT @ClientID=ClientID FROM ClientVmsTxn WITH(NOLOCK)   
     WHERE TextValue=@ClientUID AND IsActive = 1      
  
    IF EXISTS ( SELECT 1 FROM JobTitleMaster WITH(NOLOCK) WHERE JobTitleText = @JobTitle)  
		BEGIN  
			SELECT @JobTitleID=JobTitleID FROM JobTitleMaster WITH(NOLOCK) WHERE JobTitleText = @JobTitle  
		END  
    ELSE  
		BEGIN  
			INSERT INTO JobTitleMaster(JobTitleText,CompanyID)  
			VALUES(@JobTitle,@CompanyID)  
			SET @JobTitleID= IDENT_CURRENT('JobTitleMaster');  
		END  
    IF(@JobTitleID>0)  
		BEGIN  
			SET @isJobTitle = 1;  
		END;  
    
	DECLARE @PayRateTypeID INT=1 --Hourly  
	
	IF EXISTS ( SELECT 1 FROM PayRateTypeMaster WITH(NOLOCK) WHERE PayRateTypeText = @PayRateTypeText)  
		BEGIN  
			SELECT @PayRateTypeID=PayRateTypeID FROM PayRateTypeMaster WITH(NOLOCK) WHERE PayRateTypeText = @PayRateTypeText  
		END  
	

    
    DECLARE @TimeSheetEntryID INT=1 --VMS  
    --GENERATE Requirement code    
      
    IF @isJobTitle = 1 AND @JobTypeID>0 AND @ClientID >0 --AND @isCategory = 1   
		BEGIN               
			IF(@RequirementCode IS NULL)  
				BEGIN  
					SET @RequirementCode=[dbo].[UDF_SC_GetJobRequisitionNumber](3,@ClientID)  
				END  
			
			SET @Duration=0  
			
			SELECT @Duration=DATEDIFF(MONTH, @StartDate,@EndDate);  
			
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
				,CreatedBy
				,ModifiedBy
				,ModifiedDate
				,CostCenterNumber)  
			VALUES  
				 (@RequirementCode,  
				  @ClientJobcode,  
				  @JobTitleID,  
				  @JobTypeID,  
				  @ClientID,  
				  @CategoryID,  
				  0,  
				  GETDATE(),  
				  0,  
				  0,  
				  @ClientJobTitle,  
				  REPLACE(REPLACE(@JobDescription, CHAR(9), '&nbsp;&nbsp;&nbsp;&nbsp;'), CHAR(10), '<br/>'),
				  @CompanyID,  
				  @StartDate,  
				  @EndDate,  
				  @DepartmentID,  
				  @Position,  
				  REPLACE(REPLACE(@JobDescription, CHAR(9), '&nbsp;&nbsp;&nbsp;&nbsp;'), CHAR(10), '<br/>'),
				  @ExpiryDate,  
				  @Slots,  
				  @IsDisplayOnRangamSite,  
				  @FLSAClassificationID,  
				  @RequirementDuration,  
				  @TimeSheetEntryID,  
				  @CreatedBy,
				  @CreatedBy,
				  GETDATE(),
				  @CostCenterNumber);  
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
					VALUES(@RequirementID,GETDATE(),'Beeline')  
                 
					INSERT INTO requirementstatustxn(StatusID,RequirementID,ModifiedStatusDate,CompanyID)  
					VALUES(1,@RequirementID,getdate(),@CompanyID)--default pipeleine  
         
					
					---- Client Category for requirement not available in beeline 
					--INSERT INTO RequirementCategoryDetail(RequirementClientCategory,RequirementID,CreatedDate,CreatedBy,CompanyID)  
					--VALUES(@Category,@RequirementID,GETDATE(),@CreatedBy,@CompanyID)  
  
					 -- --requirement rate info    
					 INSERT INTO RequirementRate(BillRateFromClient,PayRateToCandidate,PayRateTypeID,RequirementID,CompanyID    
					 ,BillRateFromClientCurrencyID,PayRateToCandidateCurrencyID,MinPayRate,MaxPayRate)    
					 VALUES(@BillRate,@PayRate,@PayRateTypeID,@RequirementID,@CompanyID,@CurrencyID,@CurrencyID,@PayRateMinimum,@PayRateMaximum) 
  
					--shift time info 
					IF(@RequirementShiftTimingTo IS NOT NULL AND @RequirementShiftTimingFrom IS NOT NULL)
						BEGIN
							INSERT INTO RequirementShiftTimings(  
								RequirementShiftTimingFrom  
								,RequirementShiftTimingTo  
								,RequirementHoursPerWeek  
								,RequirementID  
								,CompanyID  
							  )  
							VALUES(@RequirementShiftTimingFrom,@RequirementShiftTimingTo,ISNULL(@RequirementHoursPerWeek,0),@RequirementID,@CompanyID)  
						END
					INSERT INTO RequirementDates(RequirementID,CreatedDate,ModifiedDate,ReOpenDate,CompanyID)  
					VALUES(@RequirementID,GETDATE(),GETDATE(),GETDATE(),@CompanyID)  
         
					DECLARE @AmID INT=0  
					SELECT @AmID=AccountManagerID FROM clientHolding WITH(NOLOCK)
					WHERE clientID=@ClientID  
         
					INSERT INTO RequirementUserTxn(RequirementID,RequirementManager,TeamLead,ResourceCoordinator,AccountManager,IsTLApproved,IsRCApproved
						,CompanyID,SDMID,DSDID)  
					SELECT top 1 @RequirementID,NULL,TeamLeadID,ResourceCoordinatorID,AccountManagerID,0,0,@CompanyID,SDMID,NULL  
					FROM clientHolding WITH(NOLOCK) WHERE clientID=@ClientID  AND CompanyID=@CompanyID
					--VALUES(@RequirementID,NULL,NULL,NULL,@AmID,0,0,@CompanyID)--change default isapproved  
           
					INSERT INTO RequirementStatusCommentTxn(requirementID,statusID,Comment,CompanyID,createdBy)  
					SELECT @RequirementID,1,'Auto-generated from Beeline',@CompanyID,@CreatedBy  
					 
					--INSERT INTO RequirementComment(requirementID,Comment,CompanyID,UserID)  
					--SELECT @RequirementID,@SupplierComment,@CompanyID,@CreatedBy  
					IF(@ClientUpdate is not NULL)
						BEGIN
							INSERT INTO RequirementUpdateClient(RequirementUpdateClientText,RequirementID,CompanyID,CreatedBy,CreatedDate)
							VALUES(@ClientUpdate,@RequirementID,@CompanyID,@CreatedBy,GETDATE())
						END
				END  
		END;  
  
     IF(@RequirementID>0)  
		BEGIN  
         
		SELECT TOP 1 @ZIPCodeID=ZIPCodeID,@CountryID=CountryID FROM  [dbo].[vw_SC_ZIPCodeMasterDetail]  
		 WHERE   ZIPCode =@Zipcode
		  AND LOWER(CityName) = LOWER(@CityName)
		  AND LOWER(CountryShortName) = LOWER(@CountryShortCode)
		  AND LOWER(StateShortName) = LOWER(@StateShortCode)
		  
		--- Requirement Location  not available in beeline supllier
        
       --IF(@ZIPCodeID = 0)  
       -- BEGIN    
       --  SELECT TOP 1 @ZIPCodeID = ZIPCodeID,@CountryID=CountryID FROM  [dbo].[vw_SC_ZIPCodeMasterDetail]  
       --  WHERE  ZIPCode = RTRIM(LTRIM(@ZIPCode))  
       --   AND CityName=@City  
       --   AND StateName=@State            
       -- END  
       --SELECT TOP 1 @CountryID=CountryID FROM  CountryMAster WITH(NOLOCK)  
       --where CountryShortName=CASE WHEN @Country='USA' THEN 'US' ELSE @Country END  
    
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
            @EmailSubject ='Alerts for new requirement import from Beeline.',    
            @EmailBody =@EmailBody,    
            @FromEmailID =1,    
            @SenderUserID=@CreatedBy,    
            @CompanyID=@CompanyID,    
            @ID = @EmailNotificationToUserID OUTPUT    
         
        END    
     END  

	 IF(@RequirementID=0)
		BEGIN
			SET @RequirementID=NULL;
		END
	 IF NOT EXISTS(select 1 from BeelineJobPostings WITH(NOLOCK) WHERE JobUid=@JobUid)
		BEGIN
			INSERT INTO BeelineJobPostings(JobUid,ClientUID,RequirementID)
			VALUES(@JobUid,@ClientUID,@RequirementID)
			IF(@JsonData IS NOT NULL)
				BEGIN
					INSERT INTO BeelineJobPostingsJson(JobUid,JsonData)
					VALUES(@JobUid,@JsonData)
				END
		END
   END  
  END TRY                 
   BEGIN CATCH                 
    EXEC dbo.Usperrorhandling;                 
   END CATCH;                 
     END;

GO

