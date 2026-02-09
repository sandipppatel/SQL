    
CREATE PROCEDURE[dbo].[USP_SC_IU_RequirementDetail]        
-- =============================================        
-- Author:  Sunil Patel.        
-- Create date: 18th April 2022        
-- Description: Insert Requirement Detail         
-- Parameters :         
/*Exec [USP_SC_IU_RequirementDetail] 0,'RCI-BAM-106', 'D300', '3383', 5, 1, 1, 10, 20, '2021-03-03', '2021-03-31', '1 year', 'Job description.', 'Programming.',        
    NULL, NULL, 0, 613, '2021-03-31', '2021-04-05', '500 Pearl Street', NULL, '10007', 12797, NULL, 'Development', 'Testing', 'Support', NULL, 1, 13,        
     '09:00 am', '05:00 pm', NULL, NULL, NULL, NULL, 40, NULL */        
        
-- Revised History:        
--  Name : Sunil Patel        
-- Date : 05/05/2022        
-- DESC : 1)Change datatype of experience field and insert/update requirement status   2)REmove slots column and Add contract type and job type time field        
----------------------  
--1. 27/June/25  Vaibhavi		Set IsDisplayOnRangamSite = 1 when job posted by employer   
--2. 07-Jul-2025 Aravindhan		check and Update Requirementcode in allign with RequirementID as it generated before creation of requirement 	
-- =============================================        
-- Add the parameters for the stored procedure here          
@RequirementID INT = 0,        
@RequirementCode VARCHAR(150) = NULL,        
@ClientJobCode VARCHAR(100) = NULL,        
@JobTitleID INT = 0,        
@JobTypeID INT = 0,        
@ClientID INT = 0,        
@CategoryID INT = 0,        
@PositionsOpened INT = 0,        
@RequirementOpenDate DATETIME = NULL,        
@RequirementCloseTentativeDate DATETIME = NULL,        
@RequirementDuration VARCHAR(120) = NULL,        
@RequirementJobDescription VARCHAR(MAX) = NULL,        
@IsDeleted BIT = NULL,        
@CreatedOrModifiedBy INT = 0,        
@DueDate DATETIME = NULL,        
@TentativeDate DATETIME = NULL,        
@Address1 VARCHAR(200) = NULL,        
@Address2 VARCHAR(200) = NULL,        
@ZIPCode NVARCHAR(8) = NULL,        
@AddressID INT = 0,        
@StatusID INT = 0,        
@VisaID INT = 0,        
@BillRateFromClient NUMERIC(9, 2) = 0,        
@PayRateTypeID INT = 0,        
@CompanyID INT = 1,         
@FileName VARCHAR(100) = NULL,         
@FileContent VARCHAR(MAX) = NULL,         
@FileType VARCHAR(100) = NULL,        
@FileExtension VARCHAR(100) = NULL,         
@RequirementFeedbackStatusMasterId INT = 0,         
@Comment VARCHAR(500) = NULL,        
@DepartmentID INT = 0,        
@CostCenterNumber VARCHAR(100) = NULL,        
@RemoteOptionTypeID INT = NULL,        
@ZIPCodeID INT = 0,         
@BillRateFromClientCurrencyID AS INT = NULL,        
@PayRateToCandidateCurrencyID AS INT = NULL,        
@JobCollectionID AS INT = NULL,        
@TalentChannelID  AS INT = NULL,        
@Experience  AS VARCHAR(20) = NULL,        
@JobTitleText AS VARCHAR(200) = NULL,        
@VFileName VARCHAR(100) = NULL,         
@VFileType VARCHAR(100) = NULL,        
@VFileExtension VARCHAR(100) = NULL,         
@VideoURL VARCHAR(100) = NULL,        
@ContractTypeID INT = 0,        
@HiringManagerID INT = 0,        
@AccountManager INT = NULL,        
@JobTypeTimeMasterId INT = 0,        
@Skills VARCHAR(1000) = NULL,        
@dtTable TT_SC_RequirementShiftTimingsType  READONLY        
AS        
BEGIN        
 BEGIN TRY        
  -- SET NOCOUNT ON added to prevent extra result sets from        
          
  SET NOCOUNT ON;     
      
    
    
      
  IF @TalentChannelID > 0    
   BEGIN    
    SELECT @CompanyID=CompanyID FROM LinkedServerMaster WHERE TalentChannelID = @TalentChannelID    
    END    
                 
    
  DECLARE @ID INT = 0        
      ,@ReqID INT = 0        
      ,@ParentRequirementID INT = 0        
      ,@NewRequirementID INT = 0;        
        
          
  SET @NewRequirementID = @RequirementID;        
        
       
          
        
  IF EXISTS (SELECT 1 FROM JobPostTxn WITH(NOLOCK)  WHERE JobCollectionID = @JobCollectionID  AND TalentChannelID=@TalentChannelID)        
   SET @ParentRequirementID = (select TOP 1 RequirementID FROM JobPostTxn WITH(NOLOCK)  WHERE JobCollectionID = @JobCollectionID  AND TalentChannelID=@TalentChannelID)        
        
          
  --ADD JOB TITLE IF MISSING        
  IF  EXISTS (SELECT TOP 1 JobTitleID FROM JobTitleMaster WITH(NOLOCK)  WHERE JobTitleText=@JobTitleText)        
   SET @JobTitleID = (SELECT TOP 1 JobTitleID FROM JobTitleMaster WITH(NOLOCK)  WHERE JobTitleText=@JobTitleText)        
  ELSE        
  SET @JobTitleID = 0        
        
  IF (@JobTitleID=0 OR @JobTitleID=NULL) AND @JobTitleText IS NOT NULL AND @JobTitleText <> ''        
        BEGIN        
            EXEC Usp_SC_IU_JobTitleMaster        
                @JobTitleID OUTPUT,        
                @JobTitleText;        
        END;        
        
  --Add/Update RequirementMaster        
  EXEC @ReqID = Usp_SC_IU_RequirementMaster @RequirementID        
             ,@RequirementCode        
             ,@ClientJobCode        
             ,@JobTitleID        
             ,@JobTypeID        
             ,@ClientID        
             ,@CategoryID        
             ,@PositionsOpened                     
             ,@RequirementOpenDate        
             ,@RequirementCloseTentativeDate        
             ,@RequirementDuration        
             ,@RequirementJobDescription                    
             ,@IsDeleted                     
             ,@CreatedOrModifiedBy                     
             ,@DueDate        
             ,@TentativeDate                   
             ,@CompanyID                    
             ,@DepartmentID                    
             ,@CostCenterNumber                    
             ,@RemoteOptionTypeID        
             ,@StatusID        
             ,@Experience;        
  IF (@ReqID IS NOT NULL        
   AND @ReqID <> 0)        
  BEGIN        
   DECLARE @JT VARCHAR(200) = (SELECT        
     JobTitleText        
    FROM JobTitleMaster WITH (NOLOCK)        
    WHERE JobTitleID = @JobTitleID);        
   DECLARE @NewRequirement INT = 0        
       ,@RoleID INT = 0, @CompanyUserTypeID INT = 0;        
   IF (@RequirementID IS NULL        
    OR @RequirementID = 0)        
   BEGIN        
    SET @RequirementID = @ReqID;        
    SET @NewRequirement = @ReqID;        
   END;        
     
-- check and Update Requirementcode in allign with RequirementID as it generated before creation of requirement 	 
      EXEC Usp_SC_CheckAndUpdateRequirementCode @RequirementID,@ClientID,@TalentChannelID       
        
   --LOG ENTRY        
   INSERT INTO RequirementUserLog(RequirementID,UserID,LogDate)        
         VALUES (@RequirementID,@CreatedOrModifiedBy,GETDATE())        
        
        
           
   --INSERT Lastest Jobcollection record INTO JobCollectionLog        
   INSERT INTO JobCollectionLog(JObCollectionID,Client,JobTitle,Source,Location,ZipCode,JobDescription,IsActive,IsExpired,JVID,ExpirationDate,JobScrapingCompanyID,PAI,LAI,ScoreDate,CreatedDate)        
     SELECT JC.JObCollectionID,JC.Client,JC.JobTitle,JC.Source,JC.Location,JC.ZipCode,JC.JobDescription,JC.IsActive,JC.IsExpired,JC.JVID,JC.ExpirationDate,JC.JobScrapingCompanyID,JCS.PAI,JCS.LAI,JCS.ScoreDate,getdate()         
     FROM JobCollection JC WITH(NOLOCK)         
     LEFT JOIN JobCollectionScore JCS WITH(NOLOCK)          
      ON JC.JobCollectionID = JCS.JobCollectionID           
     WHERE JC.JObCollectionID = @JobCollectionID        
        
        
   --ADD IN Job Post Transaction         
   IF NOT EXISTS (SELECT 1 FROM JobPostTxn WITH (NOLOCK) WHERE RequirementID = @ReqID AND TalentChannelID=@TalentChannelID)              
   BEGIN           
     INSERT INTO JobPostTxn(RequirementID,JobCollectionID,TalentChannelID,PostDate,CreatedBy)        
         VALUES (@RequirementID,@JobCollectionID,@TalentChannelID,GETDATE(),@CreatedOrModifiedBy)        
   END        
        
   --Add Mapping Transaction        
   IF @RequirementID <> @ParentRequirementID        
   BEGIN        
    INSERT INTO RequirementMappingTxn(RequirementID,ParentRequirementID,TalentChannelID)        
     VALUES (@RequirementID,@ParentRequirementID,@TalentChannelID)        
   END        
        
   SELECT @RequirementID;        
        
   --ADD VIDEO FILES        
   IF(@VFileName IS NOT NULL AND @VFileName<>'')        
   BEGIN        
    IF @NewRequirementID = 0  OR (NOT EXISTS (SELECT 1 FROM RequirementDocument WITH (NOLOCK) WHERE RequirementID = @ReqID and isnull(FileType,'')<>''))        
    BEGIN          
      INSERT INTO RequirementDocument(RequirementID,FileName,FileType,FileExtension,FileContent,FileUploadedBy,FileUploadedDate,CompanyID)        
            VALUES (@RequirementID,@VFileName,@VFileType,@VFileExtension,CONVERT(INT,0x00000000),@CreatedOrModifiedBy,GETDATE(),@CompanyID)             
            
    END        
    ELSE        
    BEGIN        
      UPDATE RequirementDocument SET         
             FileName=@VFileName,        
             FileType=@VFileType,        
             FileExtension=@VFileExtension,        
             FileUploadedBy=@CreatedOrModifiedBy,        
             FileUploadedDate=GETDATE(),        
             CompanyID=@CompanyID        
            WHERE RequirementID= @RequirementID and isnull(FileType,'')<>''        
    END        
   END        
           
   --ADD VIDEO URL        
   IF(@VideoURL IS NOT NULL AND @VideoURL<>'')        
   BEGIN        
    IF @NewRequirementID = 0 OR (NOT EXISTS (SELECT 1 FROM RequirementDocument WITH (NOLOCK) WHERE RequirementID = @ReqID and isnull(FileType,'')=''))              
    BEGIN        
     INSERT INTO RequirementDocument(RequirementID,FileName,FileType,FileExtension,FileContent,FileUploadedBy,FileUploadedDate,CompanyID)        
           VALUES (@RequirementID,@VideoURL,'','',CONVERT(INT,0x00000000),@CreatedOrModifiedBy,GETDATE(),@CompanyID)        
    END        
    ELSE        
    BEGIN        
     UPDATE RequirementDocument SET         
            FileName=@VideoURL,        
            FileUploadedBy=@CreatedOrModifiedBy,        
            FileUploadedDate=GETDATE(),        
            CompanyID=@CompanyID        
           WHERE RequirementID= @RequirementID and isnull(FileType,'')=''        
    END        
   END        
        
        
   --INSERT Requirement Comment          
   IF(isnull(@Comment,'') <>'')        
   BEGIN           
    IF NOT EXISTS (SELECT 1 FROM RequirementComment WITH (NOLOCK) WHERE RequirementID = @ReqID)              
    BEGIN        
      --INSERT Requirement Comment           
      INSERT INTO RequirementComment(RequirementID,Comment,UserID,CreatedDate,CompanyID)        
          VALUES (@RequirementID,@Comment,@CreatedOrModifiedBy,GETDATE(),@CompanyID)        
        
    END        
    ELSE        
    BEGIN        
      UPDATE RequirementComment SET        
            Comment=@Comment        
            ,UserID=@CreatedOrModifiedBy        
            WHERE RequirementID = @RequirementID        
    END        
   END        
        
        
   --add/update RequirementLocation for new address        
   EXEC dbo.USP_SC_IU_RequirementLocation @AddressID        
              ,@Address1        
              ,@Address2        
              ,@ZIPCode        
              ,@ZIPCodeID        
              ,@RequirementID;        
           
        
    ----add/update RequirementStatusTxn            
   EXEC USP_SC_IU_RequirementStatusTxn @StatusID        
         , @RequirementID        
        
   --add/update RequirementSkill          
   EXEC USP_SC_IU_RequirementSkill @Skills        
          ,@RequirementID;        
          
   ----add/update RequirementVisa             
   EXEC Usp_SC_IU_RequirementVisa @VisaID        
            ,@RequirementID;        
        
   -- --add/update RequirementShiftTimings             
   EXEC Usp_SC_IU_RequirementShiftTimings @RequirementID,@dtTable        
           
        
   ----add/update RequirementRate        
   EXEC Usp_SC_IU_RequirementRate @BillRateFromClient        
            --,@PayRateToCandidate        
            ,@PayRateTypeID        
            ,@RequirementID        
            ,@BillRateFromClientCurrencyID        
            ,@PayRateToCandidateCurrencyID;        
        
   ------add/update RequirementUpdateClient        
   EXEC USP_SC_IU_RequirementUpdateClient 'Post to Job Order'        
              ,@RequirementID        
              ,@CompanyID;        
           
   IF @FileContent IS NOT NULL        
    AND @FileContent <> ''        
   BEGIN        
    UPDATE [dbo].[RequirementUpdateClient]        
    SET [FileDocument] = CAST(@FileContent AS VARBINARY(MAX))        
       ,[FileType] = @FileType        
       ,[FileExtension] = @FileExtension        
       ,[FileName] = @FileName        
       ,CreatedBy = @CreatedOrModifiedBy        
       ,CreatedDate = GETDATE()        
    WHERE RequirementID = @RequirementID        
    AND CompanyID = 1;        
   END;        
        
   IF (@HiringManagerID <> 0)        
   BEGIN        
    IF NOT EXISTS        
    (        
     SELECT *        
     FROM RequirementHiringManagerTxn  WITH(NOLOCK)        
     WHERE ClientHiringManagerID = @HiringManagerID        
      AND RequirementID = @RequirementID        
    )        
     BEGIN        
     INSERT INTO RequirementHiringManagerTxn (ClientHiringManagerID,RequirementID,CompanyID)        
     SELECT @HiringManagerID,        
         @RequirementID,        
         @CompanyID        
     END        
            END        
        
    --Add/Update Account Manager        
   EXEC USP_SC_IU_RequirementUserTxn @RequirementID        
            ,@AccountManager        
            ,0        
            ,1;        
        
        
   ----add/update usp_Requirement_ContractTypes        
   IF @ContractTypeID > 0        
   BEGIN        
    IF NOT EXISTS (SELECT 1 FROM RequirementContractTypeTxn WITH (NOLOCK) WHERE RequirementID = @RequirementID)              
    BEGIN        
     INSERT INTO RequirementContractTypeTxn        
      (        
        RequirementID,        
        ContractTypeID        
      )        
     SELECT @RequirementID,        
         @ContractTypeID        
    END        
    ELSE        
    BEGIN        
     UPDATE RequirementContractTypeTxn        
     SET ContractTypeID = @ContractTypeID        
     WHERE RequirementID = @RequirementID;        
    END        
   END        
        
   -- Job Type Time        
   IF @JobTypeTimeMasterId > 0        
   BEGIN        
    UPDATE RequirementMaster        
    SET JobTypeTimeMasterId = @JobTypeTimeMasterId        
    WHERE RequirementID = @RequirementID;        
   END;        
        
   --Add Entry in Requirement Indicator for score.        
   IF EXISTS (SELECT 1 FROM  JobCollection A INNER JOIN  JobCollectionScore B ON A.JobCollectionID=B.JobCollectionID WHERE A.JobTitle = @JobTitleText AND A.JobDescription=@RequirementJobDescription AND A.ZipCode=@ZipCode     
   AND A.JobCollectionID=@JobCollectionID)        
   BEGIN        
    DECLARE @JAI decimal (5,2) = (SELECT PAI FROM  JobCollectionScore WHERE JobCollectionID=@JobCollectionID);        
    DECLARE @LAI decimal (5,2) = (SELECT LAI FROM  JobCollectionScore WHERE JobCollectionID=@JobCollectionID);        
        
    EXEC Usp_SC_IU_RequirementIndicator @RequirementID,@JobCollectionID,@JAI,@LAI,@CreatedOrModifiedBy,@ClientID,1        
   END        
        
          
   --NEW requirement Enter then email Alerts to AM        
   IF (@NewRequirement <> 0 AND @StatusID <> 18)        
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
    WHERE RM.RequirementID = @NewRequirement;        
    IF (@Email IS NOT NULL)        
    BEGIN        
     DECLARE @EmailNotificationToUserID INT;        
     EXEC usp_SC_IU_EmailNotificationToUser @EmailTo = @Email        
                ,@EmailBCC = NULL        
                ,@EmailCC = NULL        
                ,@EmailSubject = 'Alerts for New Requirement'        
                ,@EmailBody = @EmailBody        
                ,@FromEmailID = 1        
                ,@SenderUserID = @CreatedOrModifiedBy        
    ,@CompanyID=1      
    ,@EmailSentTypeID=1      
    ,@CandidateID=0      
    ,@RequirementID=0      
                ,@ID = @EmailNotificationToUserID OUTPUT;        
    END;        
           
   END;        
          
   -- Set DisplayCareerSite = On  
   UPDATE RequirementMaster  
 SET IsDisplayOnRangamSite = 1  
   WHERE RequirementID = @ReqID;  
  
  END;          
  RETURN @ReqID;        
 END TRY        
 BEGIN CATCH        
  EXEC dbo.uspErrorHandling;        
 END CATCH;        
END;

GO

