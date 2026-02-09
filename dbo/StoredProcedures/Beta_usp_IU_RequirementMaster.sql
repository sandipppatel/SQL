/****** Object:  StoredProcedure [dbo].[Beta_usp_IU_RequirementMaster]    Script Date: 26-05-2022 14:54:50 ******/    
CREATE PROCEDURE [Beta_usp_IU_RequirementMaster]    
    
-- =============================================    
-- Author :HARESH KYADA     
-- Create date : 09/13/2017    
-- Description: Insert/update RequirementMaster    
-- Parameters :     
/* EXEC  [dbo].[Usp_IU_RequirementMaster]    
   @RequirementID = 28319,    
   @RequirementCode = N'RCI-NT-TEST',    
   @JobTitleID = 15,    
   @JobTypeID = 1,    
   @ClientID = 161,    
   @CategoryID = 5,    
   @PositionsOpened = 4,    
   @Slots = 3,    
   @RequirementOpenDate = N'2015-10-15 00:00:00.000',    
   @RequirementCloseTentativeDate = N'2015-10-31 00:00:00.000',    
   @RequirementDuration = N'6 months',    
   @RequirementJobDescription = N'<p>NET</p>',    
   @ActualRequirement = NULL,    
   @IsClientUpdated = 0,    
   @IsDeleted = 0,    
   @IsRequirementOpenDateASAP = 1    
    
    
-- ============================================    
Changed History    
    
SrNo  ChangedDate   ChangedBy    Reason for Changed                       Requested by    
1   26May2022   Sandip Patel   Changed the logic for Duedate time > 0.                  Haresh and Bhavesh    
              When exsiting duedate is null then it's logic is getting NULL value and Requirement Due date not updated.    
2   29 Mar 2023   Sweta Rana    Added New field to requirement master IsDisplayOnRangamSite- Diplay reqs on rangam site when the flag is checked true- CAB 9252                 
3   01 MAY 2024   Shailesh Desai   Added New field to requirement master RequirementCloseStatusID CAB 10412                 
4  17 OCT 2024  Haresh Kyada   TentetiveStart Date param added  
5  17 JAN 2025  Haresh Kyada   TRIM @ClientJobCode 
-*/    
    
-- =============================================    
 -- Add the parameters for the stored procedure here      
 @RequirementID int = 0,    
 @RequirementCode varchar(150) = NULL,    
 @ClientJobCode varchar(100) = NULL,    
 @JobTitleID int = 0 ,    
 @JobTypeID int = 0 ,    
 @ClientID int = 0 ,    
 @CategoryID int = 0 ,    
 @PositionsOpened int = 0 ,    
 @Slots int = 0 ,    
 @RequirementOpenDate datetime = NULL,    
 @RequirementCloseTentativeDate datetime = NULL,    
 @RequirementDuration varchar(120) = NULL,    
 @RequirementJobDescription varchar(max) = NULL,    
 @ActualRequirement varchar(max) = NULL,    
 @IsClientUpdated bit = NULL,    
 @IsDeleted bit = NULL,    
 @IsRequirementOpenDateASAP bit = NULL,    
 @CreatedOrModifiedBy int    
 ,@SubjectLine VARCHAR(255)=NULL     
 ,@DueDate DATETIME =null    
 ,@IsRAR BIT = 0    
 ,@IsVetsRequirement BIT = 0    
 ,@FLSAClassificationID INT    
 ,@IsUnescortedNuclearAccess BIT=NULL    
 ,@IsExportControlRequirement BIT=NULL    
 ,@IsHeroBridgeRequirement BIT=NULL    
 ,@IsRemoteLocation BIT=NULL    
 ,@ClientJobTitle VARCHAR(250)    
 ,@IsJobPostInZipRecruiter BIT=NULL    
 ,@IsEmailToClientPartner BIT=NULL    
 ,@IsRequiredCFRCompliance BIT=NULL    
 ,@CompanyID TINYINT=NULL    
 ,@ReasonForDeclinationID INT =NULL    
 ,@IsDOTPosition  BIT=NULL    
 ,@DepartmentID  INT=NULL    
 ,@TimeSheetEntryID INT=NULL    
 ,@CostCenterNumber  VARCHAR(100) = null    
 ,@CountryID INT = 0    
 ,@IsDisplayOnRangamSite BIT=NULL    
 ,@RequirementCloseStatusID INT = 0   
 ,@TentativeDate DATETIME=NULL  
 ,@RemoteOptionTypeID INT=NULL
AS    
BEGIN    
 BEGIN TRY    
 SET NOCOUNT ON;    
 Declare @Cnt int=0, @ID int;    
 Declare @isJobTitle bit = 0,@isJobType bit = 0, @isClient bit = 0, @isCategory bit = 0     
      
 IF exists (Select 1 from JobTitleMaster Where JobTitleID = @JobTitleID)    
 Begin    
  set @isJobTitle = 1    
 End    
     
 IF exists (Select 1 from JobTypeMaster Where JobTypeID = @JobTypeID)    
 Begin    
  set @isJobType = 1    
 End    
     
 IF exists (Select 1 from ClientMaster Where ClientID = @ClientID)    
 Begin    
  set @isClient = 1    
 End    
     
 IF exists (Select 1 from CategoryMaster Where CategoryID = @CategoryID)    
 Begin    
  set @isCategory = 1    
 End    
  
IF @ClientJobCode is not null
BEGIN
SET @ClientJobCode = LTRIM(RTRIM(@ClientJobCode))
END

 IF(@CountryID = 0)    
  BEGIN    
   SET @CountryID = 1    
  END         
 IF @isJobTitle = 1 and @isJobType = 1 and @isClient = 1 and @isCategory = 1     
 BEGIN    
  IF EXISTS (SELECT 1 FROM RequirementMaster WITH (NOLOCK) WHERE RequirementID = @RequirementID)    
   BEGIN    
   IF(@IsEmailToClientPartner = 1)    
    BEGIN    
     IF(@DueDate IS NOT NULL)    
      BEGIN    
       IF (SELECT DATEDIFF(MINUTE,ISNULL(rm.DueDate, @DueDate-1),@DueDate) FROM RequirementMaster RM WITH (NOLOCK) WHERE rm.RequirementID=@RequirementID) > 0      
        BEGIN    
         IF Exists (SELECT 1 FROM ClientMaster WITH(NOLOCK) WHERE ClientID in (201,252,243,251,199,301,258,260,110)) --only for ITCS4 -> 201, FISA -> 252 , GSA -> 243, PANYNJ -> 251, NYPA -> 199, --(PHS - > 301 *Added for PHS client for sending)  Issue Reported by Dalpat 4 April 2022. -- 258(NYCERS),260 MWBE --Added on 6 April Sweta Rana Issue reported By dalpat    
          BEGIN    
           EXEC Beta_usp_IU_ClientPartnerEmail @RequirementID=@RequirementID,@CompanyID=@CompanyID    
          END    
        END    
      END    
    END    
        
    UPDATE  RequirementMaster    
    
      SET RequirementCode=@RequirementCode,    
       ClientJobCode=@ClientJobCode,    
       JobTitleID = @JobTitleID,        
       JobTypeID = @JobTypeID,        
       ClientID = @ClientID,         
       CategoryID = @CategoryID,        
       PositionsOpened = @PositionsOpened,     
       Slots = @Slots,          
       RequirementOpenDate = @RequirementOpenDate,     
       RequirementCloseTentativeDate = @RequirementCloseTentativeDate,     
       RequirementDuration = @RequirementDuration,     
       RequirementJobDescription = @RequirementJobDescription,    
       ActualRequirement = @ActualRequirement,     
       IsClientUpdated = @IsClientUpdated,     
       IsDeleted = @IsDeleted,     
       IsRequirementOpenDateASAP = @IsRequirementOpenDateASAP,    
       ModifiedBy = @CreatedOrModifiedBy,    
       ModifiedDate = getdate()    
       ,SubjectLine = @SubjectLine    
       ,DueDate = @DueDate    
       ,IsRAR = @IsRAR    
       ,IsVetsRequirement= @IsVetsRequirement    
       ,FLSAClassificationID=@FLSAClassificationID    
       ,IsUnescortedNuclearAccess=@IsUnescortedNuclearAccess    
       ,IsExportControlRequirement=@IsExportControlRequirement    
       ,IsHeroBridgeRequirement =@IsHeroBridgeRequirement     
       ,IsRemoteLocation=@IsRemoteLocation    
       ,ClientJobTitle=@ClientJobTitle    
       ,IsJobPostInZipRecruiter=@IsJobPostInZipRecruiter    
       ,IsEmailToClientPartner=@IsEmailToClientPartner    
       ,IsRequiredCFRCompliance=@IsRequiredCFRCompliance    
       ,CompanyID=@CompanyID    
       ,ReasonForDeclinationID=@ReasonForDeclinationID    
       ,IsDOTPosition=@IsDOTPosition    
       ,DepartmentID=@DepartmentID    
       ,TimeSheetEntryID = @TimeSheetEntryID    
       ,CostCenterNumber = @CostCenterNumber    
       ,CountryID = @CountryID    
       ,IsDisplayOnRangamSite=@IsDisplayOnRangamSite    
       ,RequirementCloseStatusID = @RequirementCloseStatusID    
	   ,TentativeDate=@TentativeDate  
	   ,RemoteOptionTypeID=@RemoteOptionTypeID
     WHERE  RequirementID = @RequirementID    
        
    SET @ID = @RequirementID    
        
        
    IF EXISTS(SELECT 1  FROM  UserMaster WITH(NOLOCK) WHERE UserID=@CreatedOrModifiedBy AND RoleID IN(10,31,32,37) AND IsActive=1)    
     BEGIN    
      IF NOT EXISTS(SELECT 1 FROM RequirementModifiedBySALog SALog WITH(NOLOCK) WHERE RequirementID=@ID)    
       AND EXISTS(SELECT 1 FROM RequirementMaster RM WITH(NOLOCK) WHERE RM.RequirementID=@ID AND RM.CreatedBy=0)    
       BEGIN    
        UPDATE RequirementMaster SET CreatedBy=@CreatedOrModifiedBy    
         ,CreatedDate=GETDATE() WHERE RequirementID=@ID    
       END    
      ELSE    
       BEGIN    
        IF NOT EXISTS(SELECT 1 FROM RequirementModifiedBySALog WITH(NOLOCK) WHERE RequirementID=@ID AND UserID=@CreatedOrModifiedBy)    
         BEGIN    
          INSERT INTO RequirementModifiedBySALog(RequirementID,UserID,ModifiedDate)    
          VALUES(@ID,@CreatedOrModifiedBy,GETDATE())    
       END    
       END    
     END    
   END    
  ELSE    
   BEGIN    
       
   --RequirementID RequirementCode JobTitleID JobTypeID ClientID CategoryID PositionsOpened Slots RequirementOpenDate RequirementCloseTentativeDate RequirementDuration RequirementJobDescription ActualRequirement IsClientUpdated IsDeleted IsRequirementOpenDateASAP     
   --  28392 RCI-TEST-004 16 2 1 4 0 2 NULL NULL NULL NULL NULL 0 0 0 1078 2016-01-04 00:36:49.917 1078 2016-01-04 00:36:49.917    
      
    INSERT INTO RequirementMaster    
       (    
       RequirementCode    
       ,ClientJobCode    
       ,JobTitleID    
       ,JobTypeID    
       ,ClientID    
       ,CategoryID    
       ,PositionsOpened    
       ,Slots    
       ,RequirementOpenDate    
       ,RequirementCloseTentativeDate    
       ,RequirementDuration    
       ,RequirementJobDescription    
       ,ActualRequirement    
       ,IsClientUpdated    
       ,IsDeleted    
       ,IsRequirementOpenDateASAP    
       ,CreatedBy    
       ,CreatedDate    
       ,SubjectLine    
       ,DueDate    
       ,IsRAR    
       ,IsVetsRequirement    
       ,FLSAClassificationID    
       ,IsUnescortedNuclearAccess    
       ,IsExportControlRequirement    
       ,IsHeroBridgeRequirement    
       ,IsRemoteLocation    
       ,ClientJobTitle    
       ,IsJobPostInZipRecruiter    
       ,IsEmailToClientPartner    
       ,IsRequiredCFRCompliance    
       ,CompanyID     
       ,ReasonForDeclinationID    
       ,IsDOTPosition    
       ,DepartmentID    
       ,TimeSheetEntryID    
       ,CostCenterNumber    
       ,CountryID    
       ,IsDisplayOnRangamSite    
       ,RequirementCloseStatusID    
       ,TentativeDate  
	   ,RemoteOptionTypeID
       )    
    VALUES    
       (    
       @RequirementCode,    
       @ClientJobCode,    
       @JobTitleID,      
       @JobTypeID,      
       @ClientID,     
       @CategoryID,     
       @PositionsOpened,      
       @Slots,     
       @RequirementOpenDate,      
       @RequirementCloseTentativeDate,      
       @RequirementDuration,     
       @RequirementJobDescription,     
       @ActualRequirement,      
       @IsClientUpdated,      
       @IsDeleted,     
       @IsRequirementOpenDateASAP,    
       @CreatedOrModifiedBy,    
       GetDate()    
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
       )    
      
   SET  @ID = IDENT_CURRENT('RequirementMaster')     
    
   --EXEC Usp_SC_IU_RequirementProcessTxn @RequirementID=@ID    
    
   IF(@IsEmailToClientPartner = 1)    
    BEGIN    
    IF EXISTS(    
                         SELECT 1    
                         FROM ClientMaster CM WITH (NOLOCK)    
                              INNER JOIN RequirementMaster RM WITH (NOLOCK) ON CM.ClientID = RM.ClientID    
      LEFT JOIN ClientPartnerEmail CPE WITH (NOLOCK) ON CPE.RequirementID = RM.RequirementID    
                         WHERE RM.CompanyID=@CompanyID AND CM.ClientID in (201,252,243,251,199,301,258,260,110) --only for ITCS4 -> 201, FISA -> 252 , GSA -> 243, PANYNJ -> 251, NYPA -> 199, (PHS - > 301 *Added for PHS client for sending) -- 258(NYCERS) 260(MWBE) -- Added By Sweta Rana April 6 Issue reported By Dalpat    
     AND RM.RequirementID = @ID AND CPE.RequirementID IS NULL    
                     )      
                         BEGIN    
         
                              EXEC Beta_usp_IU_ClientPartnerEmail    
                                  @RequirementID = @ID    
          ,@CompanyID=@CompanyID    
                         END;    
    END    
        
       
  END    
      
 END     
     
 RETURN  @ID     
         
 END TRY           
    BEGIN CATCH    
    EXEC dbo.uspErrorHandling     
  END CATCH;    
END

GO

