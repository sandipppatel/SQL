    
CREATE PROCEDURE [dbo].[Beta_usp_IU_RequirementDetail]              
-- =============================================              
-- Author :HARESH KYADA               
-- Create date : 09/13/2017              
-- Description: Insert RequirementDetail               
-- Parameters : Exec [Usp_IU_RequirementDetail]               
--   paratemers will pass later              
              
--Modified By sweta Rana              
--Added DSD(Director serrvice delivery) to RequirementUserTxn Table              
              
--Modified By Sweta rana - 23 march 2023              
--Added New field to requirement master IsDisplayOnRangamSite -- Display reqs on rangam site only when flag is checked true- CAB 9252               
--SrNo. UpdatedDate     UpdatedBy               Description              
--1    09-Feb-2024  Shailesh Desai          Added RecruitingManager and RecruitingLead In Requirement Level CAB ID 9201              
--2    08-March-2024    Shailesh Desai          Added DirectorFulfillmentID In Requirement Level CAB ID 10275              
--3  01-MAY-2024     Shailesh Desai   Added New field to requirement master RequirementCloseStatusID CAB 10412              
--4  17 OCT 2024  Haresh Kyada   TentetiveStart Date param added          
--5  05-Nov-2024  Srishti Gaur  added a check for @RequirementFeedbackStatusMasterId CABID:10809       
--6  07-May-2025  Aravindhan. R Includes sp  Usp_IU_RequirementPointOfContatTxn @PointOfContactID, @RequirementID    
------------------------------------------------------------------------------------------------------              
              
-- =============================================              
-- Add the parameters for the stored procedure here                
 @RequirementID INT =0              
 ,@RequirementCode VARCHAR(150) = null              
 ,@ClientJobCode VARCHAR(100) = null              
 ,@JobTitleID INT =0              
 ,@JobTypeID INT =0              
 ,@ClientID INT =0              
 ,@CategoryID INT =0              
 ,@PositionsOpened INT =0              
 ,@Slots INT =0              
 ,@RequirementOpenDate DATETIME =null              
 ,@RequirementCloseTentativeDate DATETIME =null              
 ,@RequirementDuration VARCHAR(120) =null              
 ,@RequirementJobDescription VARCHAR(max) =null              
 ,@ActualRequirement VARCHAR(max) =null              
 ,@IsClientUpdated BIT  =null              
               
 ,@IsRequirementOpenDateASAP BIT =null              
 ,@DueDate DATETIME =null              
               
 ,@IsRemoteLocation BIT=0               
 ,@Address1 VARCHAR(200)=NULL              
 ,@Address2  VARCHAR(200)=NULL              
 ,@ZIPCode VARCHAR(20)=NULL              
 ,@ZIPCodeID INT = 0              
 ,@AddressID INT =0              
              
 --,@RequirementMarketingNoteText VARCHAR(max) = null              
                
 ,@MandatorySkill1 VARCHAR(500) =null              
 ,@MandatorySkill2 VARCHAR(500)=null              
 ,@MandatorySkill3 VARCHAR(500)=null              
 ,@MandatorySkill4 VARCHAR(500)=null              
                 
 ,@StatusID INT =0                 
 ,@VisaID INT =0              
                 
 --,@RequirementShiftTimingFrom VARCHAR(8) = null              
 --,@RequirementShiftTimingTo VARCHAR(8) =null              
 --,@RequirementHoursPerWeek NUMERIC(8,2)=0              
               
 ,@InterviewStartDate datetime =null              
 ,@InterviewEndDate datetime  =null              
                 
 ,@BillRateFromClient NUMERIC(9,2) = 0              
 ,@PayRateToCandidate NUMERIC(9,2) =0              
 ,@PayRateTypeID  INT =0              
                 
 --,@RequirementUpdateClientText VARCHAR(max) =null              
                 
 ,@ClientContactTxnID INT = null              
              
 ,@RequirementManager INT = null              
 ,@ResourceCoordinator INT  =null              
 ,@TeamLead INT =null               
 ,@AccountManager INT =null              
 ,@BDMUserID INT=0              
 ,@SDMID INT = 0              
 ,@IsTLApproved BIT =0              
 --,@IsRCApproved BIT =0              
                
 ,@ContractTypeIDs VARCHAR(MAX) = null               
 ,@HiringManagerID INT = null     
 ,@SubClientID INT= null              
 ,@SubjectLine VARCHAR(255)=NULL              
 ,@IsRAR BIT = 0               
 ,@IsVetsRequirement BIT = 0              
 ,@SkillIDStr varchar(255) = null              
               
 ,@IsDeleted BIT =null              
 ,@CreatedOrModifiedBy INT=0              
 ,@FLSAClassificationID int = 0               
 ,@OverWriteKeywords VARCHAR(MAX)=NULL               
 ,@RequirementClientCategory VARCHAR(500) = null              
 ,@IsUnescortedNuclearAccess BIT=NULL              
 ,@IsExportControlRequirement BIT=NULL              
 ,@IsHeroBridgeRequirement BIT=NULL              
 ,@RequirementUpdateClientText  VARCHAR(MAX) = null              
 ,@ClientJobTitle VARCHAR(250)=NULL              
 ,@IsJobPostInZipRecruiter BIT=NULL              
 ,@IsEmailToClientPartner BIT=NULL              
 ,@IsRequiredCFRCompliance BIT=NULL              
 ,@CompanyID TINYINT=NULL                
 ,@IsDOTPosition  BIT=NULL              
 ,@ATTACH Beta_AttachmentType READONLY              
 ,@ShiftTimings Beta_RequirementShiftTimingsType READONLY              
 ,@ReasonForDeclinationID INT = NULL              
 ,@StatusComment  VARCHAR(500) = null              
 ,@DSDID INT=0              
 ,@IntakeCallOrSpotlightCallNotes VARCHAR(MAX)=NULL              
 ,@DepartmentID INT=NULL              
 ,@TimeSheetEntryID INT=NULL              
 ,@CostCenterNumber  VARCHAR(100) = null              
 ,@CountryID INT = 0               
 ,@IsSkillUpdated bit  = 0              
 ,@MinPayRate decimal(9,2)  = 0              
 ,@MaxPayRate decimal(9,2)  = 0              
 ,@PayRateComments varchar(500) = null              
 ,@IsDisplayOnRangamSite BIT=NULL              
 ,@RecruitingManager INT = 0              
 ,@RecruitingLead INT = 0              
 ,@DirectorFulfillmentID INT = 0              
 ,@RequirementCloseStatusID INT = 0              
 ,@TentativeDate DATETIME=NULL          
 ,@RequirementFeedbackStatusMasterId INT = 0          
 ,@Comment VARCHAR(500)=NULL           
 ,@ReasonToReject VARCHAR(100) = NULL          
 ,@RemoteOptionTypeID INT=NULL      
 ,@PointOfContactID INT = NULL    
    
     
    
AS              
BEGIN              
 BEGIN TRY              
 -- SET NOCOUNT ON added to prevent extra result sets from              
               
 SET NOCOUNT ON;              
 DECLARE @ID INT=0, @ReqID INT = 0               
               
              
 --WHEN Status other than Declined ReasonForDecliantionID=NULL              
 IF(@StatusID <> 8)              
  BEGIN              
   SET @ReasonForDeclinationID=NULL              
  END              
 IF(@StatusID <> 3)              
  BEGIN              
   SET @RequirementCloseStatusID=NULL              
  END              
 IF(@CountryID = 0)              
  BEGIN              
   SET @CountryID = 1              
  END              
      
 --Add/Update RequirementMaster              
 Exec @ReqID = Beta_Usp_IU_RequirementMaster  @RequirementID               
  ,@RequirementCode              
  ,@ClientJobCode              
  ,@JobTitleID               
  ,@JobTypeID               
  ,@ClientID               
  ,@CategoryID               
  ,@PositionsOpened               
  ,@Slots               
  ,@RequirementOpenDate               
  ,@RequirementCloseTentativeDate               
  ,@RequirementDuration               
  ,@RequirementJobDescription               
  ,@ActualRequirement               
  ,@IsClientUpdated               
  ,@IsDeleted               
  ,@IsRequirementOpenDateASAP              
  ,@CreatedOrModifiedBy              
  ,@SubjectLine              
  ,@DueDate              
  ,@IsRAR              
  ,@IsVetsRequirement              
  ,@FLSAClassificationID              
  ,@IsUnescortedNuclearAccess               
  ,@IsExportControlRequirement              
  ,@IsHeroBridgeRequirement              
  ,@IsRemoteLocation              
  ,@ClientJobTitle        
  ,@IsJobPostInZipRecruiter               
  ,@IsEmailToClientPartner              
  ,@IsRequiredCFRCompliance              
  ,@CompanyID              
  ,@ReasonForDeclinationID              
  ,@IsDOTPosition              
  ,@DepartmentID              
  ,@TimeSheetEntryID              
  ,@CostCenterNumber              
  ,@CountryID              
  ,@IsDisplayOnRangamSite       
  ,@RequirementCloseStatusID          
  ,@TentativeDate       
  ,@RemoteOptionTypeID      
           
 DECLARE @JT VARCHAR(200) = '';          
          
 IF (@ReqID IS NOT NULL AND @ReqID <> 0 )              
 BEGIN              
  SET @JT = (SELECT          
     JobTitleText          
    FROM JobTitleMaster WITH (NOLOCK)          
    WHERE JobTitleID = @JobTitleID);          
          
  DECLARE @NewRequirement int=0            
  ,@RoleID INT = 0          
  ,@CompanyUserTypeID INT = 0;          
          
  IF (@RequirementID IS NULL OR @RequirementID = 0)              
    BEGIN              
     SET @RequirementID =@ReqID              
     SET @NewRequirement=@ReqID              
    END              
                 
  --SELECT @RequirementID              
  --point Calulation              
  EXEC Beta_usp_IU_RequirementPointCalc @CompanyID, @RequirementID              
              
  --update from client              
  IF ((SELECT COUNT(0) FROM @ATTACH)>0 AND (@RequirementUpdateClientText IS NULL OR @RequirementUpdateClientText='' ))              
  BEGIN              
 SET @RequirementUpdateClientText='Client Update'              
  END              
          
  EXEC Beta_Usp_IU_RequirementUpdateClient @CompanyID               
            ,@RequirementID              
            ,@RequirementUpdateClientText              
              
  UPDATE [dbo].[RequirementUpdateClient]              
     SET [FileDocument]=a.AttachedDocument              
     ,[FileType]=a.DocumentType              
     ,[FileExtension]=a.DocumentExtension              
     ,[FileName]=a.AttachmentName               
     ,CreatedBy=@CreatedOrModifiedBy              
     ,CreatedDate=GETDATE()              
     FROM @ATTACH a              
     WHERE RequirementUpdateClient.RequirementID=@RequirementID           
      AND RequirementUpdateClient.CompanyID=@CompanyID               
              
   --overwrite keywords log              
   IF(@OverWriteKeywords IS NOT NULL OR @OverWriteKeywords<>'')              
    BEGIN              
     INSERT INTO RequirementJobDescOverWriteKeywords(RequirementID,OverWriteKeyword,UserID,AllowedDate,TextType,CompanyID)              
     VALUES(@RequirementID,@OverWriteKeywords,@CreatedOrModifiedBy,GETDATE(),1,@CompanyID)              
    END              
   --end of log              
                 
   --Client Category              
   EXEC [dbo].[Beta_Usp_IU_RequirementCategoryDetail]               
        @RequirementClientCategory              
        ,@RequirementID              
        ,@CreatedOrModifiedBy              
     ,@CompanyID              
                  
   --Requirement business  Development Manager              
   EXEC dbo.Beta_Usp_IU_RequirementBusinessDevelopmentManagerUserTxn @RequirementID,@BDMUserID,@CompanyID               
                     
   --Code Added for When user enter ZipCode but not select from list ON 22 FEB 2023 By Shailesh Desai            
   DECLARE @cnt INT = 0 --Code added for check multiple zipcode on 23 Feb 2023  by Shailesh Desai              
                 
   SELECT @cnt = count(1) FROM ZipCodeMaster ZM WITH(NOLOCK)                         
     INNER JOIN CITYMASTER  CM WITH(NOLOCK) on CM.cityid = ZM.cityid                          
     inner join statemaster sm WITH(NOLOCK) on sm.stateid = cm.stateid                      
     WHERE sm.countryid = @CountryID AND ZipCode = RTRIM(LTRIM(@ZIPCode))              
                  
   IF(@cnt = 1)              
     BEGIN              
     SELECT TOP 1 @ZIPCodeID = ZIPCodeID FROM ZipCodeMaster ZM WITH(NOLOCK)                         
       INNER JOIN CITYMASTER  CM WITH(NOLOCK) on CM.cityid = ZM.cityid                          
       inner join statemaster sm WITH(NOLOCK) on sm.stateid = cm.stateid                      
       WHERE sm.countryid = @CountryID AND ZipCode = RTRIM(LTRIM(@ZIPCode))              
     END                   
                 
   --END Code added for check multiple zipcode on 23 Feb 2023  by Shailesh Desai              
              
 --add/update RequirementLocation for new address              
 EXEC dbo.Beta_USP_IU_RequirementLocation  @Address1, @Address2, @ZIPCode,@ZIPCodeID,@RequirementID,@IsRemoteLocation,@CompanyID           
     
 EXEC Usp_IU_RequirementPointOfContatTxn @PointOfContactID, @RequirementID;     
              
 IF(@IsTLApproved=1)              
 BEGIN              
  EXEC Usp_SC_IU_RequirementProcessTxn @RequirementID              
 END              
                
 -- Job Review and Feedback          
 SELECT           
  @RoleID = UM.RoleID          
  ,@CompanyUserTypeID = RM.CompanyUserTypeID           
 FROM UserMaster UM WITH (NOLOCK)          
 INNER JOIN RoleMaster RM WITH (NOLOCK) ON UM.RoleID = RM.RoleID          
 WHERE UM.UserID = @CreatedOrModifiedBy;          
          
 IF ((@CompanyUserTypeID = 1 OR @CompanyUserTypeID = 2)           
 AND NOT EXISTS (SELECT 1 FROM RequirementFeedbackStatusTxn WITH (NOLOCK) WHERE RequirementID = @ReqID) AND @RequirementFeedbackStatusMasterId !=0)  --CABID:10809        
 BEGIN          
  INSERT INTO RequirementFeedbackStatusTxn           
  (          
   RequirementID,          
   RequirementFeedbackStatusMasterId,          
   Comment,          
   CreatedDate,          
   CreatedBy,          
   IsMemberOrUser          
  )          
  VALUES (@ReqID, @RequirementFeedbackStatusMasterId, @Comment, GETDATE(), @CreatedOrModifiedBy, 1);   
  
  EXEC Beta_usp_IU_RequirementStatusTxn @StatusID = @StatusID          
         ,@RequirementID =@RequirementID          
         ,@ReasonToReject = @ReasonToReject          
         ,@CompanyID=@CompanyID          
         ,@JobTitle = @JT          
         ,@JobTypeID =@JobTypeID          
        ,@StatusComment = @StatusComment          
         ,@CreatedOrModifiedBy=@CreatedOrModifiedBy;          
 END;          
 ELSE          
 BEGIN  
 
  EXEC Beta_usp_IU_RequirementStatusTxn @StatusID = @StatusID          
          ,@RequirementID =@RequirementID          
          ,@ReasonToReject = @ReasonToReject          
          ,@CompanyID=@CompanyID          
          ,@JobTitle = @JT          
          ,@JobTypeID =@JobTypeID          
          ,@StatusComment = @StatusComment          
          ,@CreatedOrModifiedBy = @CreatedOrModifiedBy;          
                      
 END;          
          
 IF @StatusID = 6          
 BEGIN          
  SET @RequirementFeedbackStatusMasterId = 6;          
 END;          
          
 IF @RequirementFeedbackStatusMasterId > 1          
  BEGIN          
   IF (@RequirementFeedbackStatusMasterId = 3) OR ((SELECT TOP 1 RequirementFeedbackStatusMasterId          
     FROM RequirementFeedbackStatusTxn WITH (NOLOCK)          
     WHERE RequirementID = @ReqID          
     ORDER BY RequirementFeedbackStatusTxnId DESC) = 3)          
    BEGIN          
     IF (@CompanyUserTypeID = 2) AND (SELECT StatusID FROM RequirementStatusTxn WITH (NOLOCK) WHERE RequirementID = @ReqID) <> 5          
     BEGIN          
      EXEC Beta_usp_IU_RequirementStatusTxn @StatusID = 4          
              ,@RequirementID = @RequirementID          
              ,@ReasonToReject = @ReasonToReject          
              ,@CompanyID = @CompanyID          
              ,@JobTitle = @JT          
              ,@JobTypeID = @JobTypeID          
              ,@StatusComment=@StatusComment          
              ,@CreatedOrModifiedBy =@CreatedOrModifiedBy                        
     END;          
    END;          
    ELSE          
    IF (@RequirementFeedbackStatusMasterId = 2)          
     OR ((SELECT TOP 1 RequirementFeedbackStatusMasterId FROM RequirementFeedbackStatusTxn WITH (NOLOCK)          
      WHERE RequirementID = @ReqID          
      ORDER BY RequirementFeedbackStatusTxnId DESC) = 2)          
    BEGIN          
     IF (SELECT StatusID FROM RequirementStatusTxn WITH (NOLOCK) WHERE RequirementID = @ReqID) = 4          
     BEGIN    
 
      EXEC Beta_usp_IU_RequirementStatusTxn @StatusID=5          
              ,@RequirementID=@RequirementID          
              ,@ReasonToReject=@ReasonToReject          
              ,@CompanyID=@CompanyID          
              ,@JobTitle=@JT          
              ,@JobTypeID=@JobTypeID          
              ,@StatusComment=@StatusComment          
              ,@CreatedOrModifiedBy=@CreatedOrModifiedBy;          
     END;          
    END;      
    ELSE          
    BEGIN          
     ----add/update RequirementStatusTxn    
   -- IF(@RequirementFeedbackStatusMasterId <> 6)
	BEGIN
     EXEC Beta_usp_IU_RequirementStatusTxn @StatusID=@StatusID          
             ,@RequirementID=@RequirementID          
             ,@ReasonToReject=@ReasonToReject          
             ,@JobTitle=@JT          
             ,@JobTypeID=@JobTypeID          
             ,@CompanyID=@CompanyID          
             ,@StatusComment=@StatusComment          
             ,@CreatedOrModifiedBy=@CreatedOrModifiedBy; 
			 END;
    END; ;          
    IF NOT EXISTS (SELECT 1          
      FROM RequirementFeedbackStatusTxn WITH (NOLOCK)          
      WHERE RequirementID = @ReqID          
      AND @RequirementFeedbackStatusMasterId <> 4          
      AND RequirementFeedbackStatusMasterId = @RequirementFeedbackStatusMasterId)          
    BEGIN          
     INSERT INTO RequirementFeedbackStatusTxn (RequirementID,          
      RequirementFeedbackStatusMasterId,          
      Comment,          
      CreatedDate,          
      CreatedBy,          
      IsMemberOrUser)          
     VALUES (@ReqID, @RequirementFeedbackStatusMasterId, CASE WHEN ((@Comment IS NULL OR @Comment = '')           
     AND @StatusID = 6 AND (@ReasonToReject IS NOT NULL AND @ReasonToReject <> ''))           
     THEN @ReasonToReject ELSE @Comment END, GETDATE(), @CreatedOrModifiedBy, 1);          
    END;          
    IF EXISTS (SELECT          
       1          
      FROM RequirementCommunityTxn RCT WITH (NOLOCK)          
      JOIN CommunityRequest CR WITH (NOLOCK)          
       ON RCT.CommunityRequestID = CR.CommunityRequestID          
      JOIN CommunityMemberMaster CM WITH (NOLOCK)          
       ON CM.CommunityMemberID = CR.RequestedBy          
      LEFT JOIN CommunityMemberRoleTxn CMRT WITH (NOLOCK)          
       ON CMRT.CommunityMemberID = CM.CommunityMemberID          
      WHERE CMRT.CommunityRoleID = 1          
      AND RCT.RequirementID = @ReqID          
      AND CM.CommunityMemberTypeID = 1)          
     AND (SELECT          
       StatusID          
      FROM RequirementStatusTxn WITH (NOLOCK)          
      WHERE RequirementID = @ReqID)          
     = 5          
    BEGIN      
 
     EXEC Beta_usp_IU_RequirementStatusTxn @StatusID = 1          
             ,@RequirementID=@RequirementID          
             ,@ReasonToReject=@ReasonToReject          
             ,@JobTitle=@JT          
             ,@JobTypeID=@JobTypeID          
             ,@CompanyID=@CompanyID          
             ,@StatusComment=@StatusComment          
             ,@CreatedOrModifiedBy=@CreatedOrModifiedBy;          
          
     INSERT INTO RequirementFeedbackStatusTxn (RequirementID,          
     RequirementFeedbackStatusMasterId,          
     Comment,          
     CreatedDate,          
     CreatedBy,          
     IsMemberOrUser)          
      VALUES (@ReqID, 2, 'Auto approved as same user with Admin and HR role', GETDATE(),           
      (SELECT TOP 1 CM.CommunityMemberID FROM RequirementCommunityTxn RCT WITH (NOLOCK)           
      JOIN CommunityRequest CR WITH (NOLOCK) ON RCT.CommunityRequestID = CR.CommunityRequestID           
      JOIN CommunityMemberMaster CM WITH (NOLOCK) ON CM.CommunityMemberID = CR.RequestedBy           
      LEFT JOIN CommunityMemberRoleTxn CMRT WITH (NOLOCK) ON CMRT.CommunityMemberID = CM.CommunityMemberID           
      WHERE CMRT.CommunityRoleID = 1 AND RCT.RequirementID = @RequirementID AND CM.CommunityMemberTypeID = 1), 2);          
    END;          
   END;          
 --=========================================================================================================          
          
   --add/update RequirementMarketingNote               
   --EXEC Usp_IU_RequirementMarketingNote @RequirementMarketingNoteText, @RequirementID,@CompanyID               
               
 -- Add / Update Requirementskill Table               
 IF ( @IsSkillUpdated  = 1 )               
 --IF ( @SkillIDStr IS NOT NULL AND @IsSkillUpdated  = 1 )               
 BEGIN              
  exec Beta_Usp_IU_RequirementSkillsAI @RequirementID,@SkillIDStr,@CreatedOrModifiedBy,0              
 END              
              
   --add/update RequirementSkill                
    EXEC Beta_Usp_IU_RequirementSkill @MandatorySkill1              
    ,@MandatorySkill2              
    ,@MandatorySkill3              
    ,@MandatorySkill4              
    ,@RequirementID                
    ,@CompanyID               
                   
   --add/update RequirementStatusTxn    
    
   EXEC Beta_Usp_IU_RequirementStatusTxn @StatusID              
    ,@RequirementID              
    ,@CompanyID               
    ,@StatusComment              
    ,@CreatedOrModifiedBy                      
                   
   --add/update RequirementVisa                   
   EXEC Beta_Usp_IU_RequirementVisa @VisaID              
    ,@RequirementID              
    ,@CompanyID                  
               
    -- --add/update RequirementShiftTimings                
                  
    UPDATE [dbo].RequirementShiftTimings              
    SET [RequirementShiftTimingFrom] = a.RequirementShiftTimingFrom              
     ,RequirementShiftTimingTo = a.RequirementShiftTimingTo              
     ,RequirementHoursPerWeek  = ISNULL(A.RequirementHoursPerWeek,DATEDIFF(HOUR,  convert(datetime,a.RequirementShiftTimingFrom),convert(datetime,a.RequirementShiftTimingTo)))              
     ,RequirementID=@RequirementID              
     ,CompanyID = @CompanyID               
     ,FirstTimeZoneId=TimeZoneCode              
    FROM @ShiftTimings a              
     WHERE a.RequirementShiftTimingID = RequirementShiftTimings.RequirementShiftTimingID              
                    
   INSERT INTO [dbo].RequirementShiftTimings              
    (RequirementShiftTimingFrom              
    ,RequirementShiftTimingTo              
    ,RequirementHoursPerWeek              
    ,RequirementID              
    ,CompanyID              
    ,FirstTimeZoneId)              
   SELECT A.RequirementShiftTimingFrom              
    ,A.RequirementShiftTimingTo              
    ,ISNULL(A.RequirementHoursPerWeek,DATEDIFF(HOUR,  convert(datetime,a.RequirementShiftTimingFrom),convert(datetime,a.RequirementShiftTimingTo)))              
    ,@RequirementID              
    ,@CompanyID              
    ,TimeZoneCode              
   FROM @ShiftTimings a              
   WHERE a.RequirementShiftTimingID=0              
   --EXEC Beta_Usp_IU_RequirementShiftTimings @RequirementShiftTimingFrom              
   -- ,@RequirementShiftTimingTo               
   -- ,@RequirementHoursPerWeek              
   -- ,@RequirementID              
   -- ,@CompanyID                
               
   -- --add/update RequirementInterviewDates                   
   EXEC Beta_Usp_IU_RequirementInterviewDates  @InterviewStartDate              
    ,@InterviewEndDate              
    ,@RequirementID               
    ,@CompanyID                    
               
   ----add/update RequirementRate             
   EXEC Beta_Usp_IU_RequirementRate @BillRateFromClient                         
    ,@PayRateToCandidate               
    ,@PayRateTypeID                
    ,@RequirementID              
    ,@CompanyID              
    ,@MinPayRate               
    ,@MaxPayRate              
    ,@PayRateComments              
                      
          
   ------add/update Usp_IU_RequirementVMSManager              
   EXEC Beta_Usp_IU_RequirementVMSManager @RequirementID              
    ,@ClientContactTxnID              
    ,@CompanyID               
                 
   ----add/update Usp_IU_RequirementUserTxn               
   EXEC Beta_Usp_IU_RequirementUserTxn @RequirementID              
    ,@RequirementManager              
    ,@TeamLead              
    ,@ResourceCoordinator              
    ,@AccountManager              
    ,@IsTLApproved              
    ,1              
    ,@CompanyID               
    ,@SDMID              
    ,@DSDID                
    ,@CreatedOrModifiedBy              
    ,@RecruitingManager              
    ,@RecruitingLead              
    ,@DirectorFulfillmentID              
                
   ------add/update usp_Requirement_ContractTypes              
   IF @JobTypeID = 1               
    BEGIN              
     Exec Beta_usp_IU_Requirement_ContractTypes  @RequirementID              
      ,@ContractTypeIDs              
      ,@CompanyID               
    END               
   ELSE              
    BEGIN              
     DELETE FROM RequirementContractTypeTxn WHERE RequirementID = @RequirementID              
    END               
                 
   ----add/update usp_Requirement_HiringManager              
   EXEC Beta_usp_IU_Requirement_HiringManager  @RequirementID              
    ,@HiringManagerID              
    ,@CompanyID                
               
   --------add/update usp_Requirement_SubClient              
   EXEC Beta_usp_IU_Requirement_SubClient  @RequirementID              
    ,@SubClientID              
    ,@CompanyID               
              
   ----Insert into RequirementIntakeCallTxn               
   IF(@IntakeCallOrSpotlightCallNotes IS NOT NULL)              
    BEGIN              
     IF NOT EXISTS(SELECT 1 FROM RequirementIntakeCallTxn WITH(NOLOCK) WHERE RequirementID=@RequirementID AND CompanyID=@CompanyID)              
      BEGIN              
       INSERT INTO RequirementIntakeCallTxn(RequirementID,IntakeCallOrSpotlightCallNotes,CompanyID)              
       VALUES(@RequirementID,@IntakeCallOrSpotlightCallNotes,@CompanyID)              
      END              
     ELSE              
      BEGIN              
       UPDATE RequirementIntakeCallTxn               
        SET IntakeCallOrSpotlightCallNotes=@IntakeCallOrSpotlightCallNotes        
        WHERE RequirementID=@RequirementID AND CompanyID=@CompanyID              
      END              
    END              
   --End of RequirementIntakeCallTxn              
                 
   ------- AI User Auto Assessment candidate to this Requirement.               
   DECLARE @ARTIE INT= 0              
   SELECT @ARTIE = Keyvalue from Appconfig WITH(NOLOCK) where KeyText = 'AssessmentWithARTIE'              
   IF @ARTIE = 1              
   BEGIN              
    EXEC dbo.USP_ML_I_AssessmentWithEmail @RequirementID              
   END              
   IF @ARTIE = 2              
   BEGIN              
    EXEC dbo.USP_ML_I_AssessmentWithEmail2 @RequirementID              
   END              
              
              
   ----NEW requirement Enter then email Alerts to AM              
   IF (@NewRequirement<>0)              
    BEGIN              
     DECLARE @Email VARCHAR(255)=NULL              
     DECLARE @EmailBody VARCHAR(MAX)              
                 
     SELECT @EmailBody=EmailAlertText FROM emailalertsTemplate WITH(NOLOCK) WHERE EmailAlertType=1              
     SELECT               
      @EmailBody=REPLACE(@EmailBody,'#RequirementID#',RM.RequirementID),              
      @EmailBody=REPLACE(@EmailBody,'#RequirementCode#',RM.RequirementCode),              
     @EmailBody=REPLACE(@EmailBody,'#ClientName#',CM.ClientName),              
      @EmailBody=REPLACE(@EmailBody,'#JobTitleText#',JTM.JobTitleText),              
      @EmailBody=REPLACE(@EmailBody,'#JobLocation#',AD.CityName+ ','+AD.StateShortName+','+AD.ZIPCode),              
      @EmailBody=REPLACE(@EmailBody,'#AccountManager#',AM.DisplayUserName),              
      @EmailBody=REPLACE(@EmailBody,'#TeamLead#',ISNULL(TL.DisplayUserName,''))              
      ,@Email=fm.email               
     FROM RequirementMaster RM WITH(NOLOCK)               
       INNER JOIN ClientMaster CM WITH(NOLOCK)               
        on cm.ClientID=rm.ClientID              
       INNER JOIN JobTitleMaster JTM WITH(NOLOCK)              
        on jtm.JobTitleID=RM.JobTitleID              
       INNER JOIN  RequirementLocation RL WITH(NOLOCK)              
        on rl.RequirementID=RM.RequirementID              
       INNER JOIN  Beta_vw_AddressDetail AD WITH(NOLOCK)               
        on ad.AddressID=RL.AddressID              
       LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK)              
        on RUT.RequirementID=RM.RequirementID              
       INNER JOIN  UserMaster AM WITH(NOLOCK)               
        on AM.UserID=RUT.AccountManager              
       LEFT JOIN UserMaster TL WITH(NOLOCK)               
        on TL.UserID=RUT.TeamLead              
       INNER JOIN  UserAlerts UA WITH(NOLOCK)       
        on ua.StateID=ad.StateID              
       LEFT JOIN UserCompanyTxn UCT WITH(NOLOCK)              
        on uct.UserID=UA.UserID and uct.ClientAccountTypeID=1             LEFT JOIN FromEmailMaster FM WITH(NOLOCK)              
        on fm.FromEmailID=uct.FromEmailID                
       where RM.RequirementID=@NewRequirement                   
                 
    IF(@Email IS NOT NULL)              
     BEGIN              
      DECLARE @EmailNotificationToUserID INT              
      EXEC Beta_usp_IU_EmailNotificationToUser               
       @EmailTo=@Email,              
       @EmailBCC =NULL,              
       @EmailCC =NULL,              
       @EmailSubject ='Alerts for New Requirement',              
       @EmailBody =@EmailBody,              
       @FromEmailID =1,              
       @SenderUserID=@CreatedOrModifiedBy,              
       @CompanyID=@CompanyID,              
       @ID = @EmailNotificationToUserID OUTPUT              
     END              
    END              
              
   --IF(@ReqID>0)              
   -- BEGIN              
   --  print 'temporary comment on dev its required on staging and prod'              
   --  --EXEC Usp_SC_LinkedServer_PushRequirment @RequirementID=@ReqID              
   -- END              
  END                    
          
          
          
 SELECT @ReqID              
 RETURN @ReqID                       
 END TRY                     
 BEGIN CATCH              
   EXEC dbo.uspErrorHandling               
 END CATCH;              
END

GO

