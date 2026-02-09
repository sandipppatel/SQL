CREATE PROCEDURE [dbo].[Beta_usp_IU_OfferAccepted_BackGroundCheck]  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 23/01/2019  
-- Description : Insert/update backGroundCheck  
-- Parameters : Exec [Beta_usp_IU_OfferAccepted_BainsckGroundCheck]  
--  ============================================  
--Change History ----------------------------------------------------------------------------    
--SrNo.  Changed by  Changed Date   Desc.    
--1   Sweta rana  20-9-2019  Entry in Candiate Flag when IsSunshine=1 and Delete the entry when IsSunshine=0 --Enter  Medical Degree when IsSunshine=0  
--2   Sweta Rana  4-3-2020  Added IsWorkingOffsiteOrOnSite in OfferAccepted Master table  
--3   Sandip & Shailesh 09Apr2024  Get actual zipcodeID from given a institute address zipcode from background log and Relevant recods updated in table (HiredCandidateLog).  
--4   Brijesh   12/03/2025  CAB 11432  
-- =============================================  
@BackgroundAndDrugCheckID INT=0   
,@OfferAcceptedID INT =0   
,@HiringBackgroundAndDrugCheckStatus VARCHAR(250)=NULL  
,@ApplicableSSN VARCHAR(250)=NULL  
,@DrugSpecimenNumber VARCHAR(250)=NULL  
,@LaboratoryName VARCHAR(500)=NULL  
,@DrugTestComment VARCHAR(MAX)=NULL  
,@BackgroundComment  VARCHAR(500)=NULL  
  
,@RequirementID INT=0  
,@RequirementCode VARCHAR(150) = NULL  
,@JobTitleID INT=0  
,@ClientJobTitle VARCHAR(250)=NULL  
,@IsDOTPosition  BIT=NULL  
,@RequirementDuration VARCHAR(120) =NULL  
,@RequirementOpenDate DATETIME=NULL  
,@RequirementCloseTentativeDate DATETIME =NULL  
,@IsRemoteLocation BIT=NULL  
,@ReqAddress1 VARCHAR(200)=NULL  
,@ReqZIPCode VARCHAR(20)=NULL  
,@ZIPCodeID INT=0  
,@ClientID INT=0  
,@SubClientID INT= NULL  
,@HiringManagerID INT=NULL  
,@VMSManagerID INT=0  
  
,@BillRateFromClient NUMERIC(9,2) = 0  
,@PayRateToCandidate NUMERIC(9,2) = 0  
,@OverTimeBillRate NUMERIC(9,2) = 0  
,@ActualBillRate NUMERIC(9,2) = 0  
,@PayRateTypeID INT=0  
,@Comments VARCHAR(MAX)=NULL  
,@OfferAcceptedStartDate DATETIME=NULL  
,@OfferAcceptedEndDate DATETIME =NULL  
  
,@CandidateID INT=0  
,@Prefix VARCHAR(10) = NULL  
,@FirstName VARCHAR(50) = NULL  
,@MiddleName VARCHAR(30) = NULL  
,@LastName VARCHAR(50) = NULL  
,@Email VARCHAR(255) = NULL  
,@Mobile VARCHAR(15) = NULL  
,@Home VARCHAR(15) = NULL  
,@Work VARCHAR(15) = NULL  
,@WorkExt VARCHAR(10) = NULL    
,@Birthdate DATETIME = NULL  
,@CandidateAddress1 VARCHAR(200)=NULL  
,@CandidateAddress2 VARCHAR(200)=NULL  
,@CandidateZIPCode VARCHAR(20)=NULL  
,@CandidateZIPCodeID INT=0  
  
,@AlternateName VARCHAR(100)=null  
,@AlternateEmail VARCHAR(255)=null  
,@AlternateContact VARCHAR(20)=null  
,@RelationshipOfContact VARCHAR(50)=null  
  
  
,@DegreeName VARCHAR(255) = NULL  
,@InstitutionName VARCHAR(255) = NULL  
,@InsAddress VARCHAR(200) = NULL  
,@InsZipcode VARCHAR(20) = NULL  
,@PassingYear INT=0  
,@IsGraduate BIT=NULL  
,@EduMajor VARCHAR(50) = NULL  
,@EduMinor VARCHAR(50) = NULL  
,@EducationDetails VARCHAR(max) = NULL  
,@MedicalDegree VARCHAR(255)=NULL  
  
,@IsRegisteredNurse BIT=0  
,@LicenseNumber VARCHAR(200)=NULL  
,@LicenseExpirationDate DATETIME=NULL  
  
,@IsAdmittedToCrime BIT=0  
,@CRAddress VARCHAR(200)=NULL  
,@CRZipCode VARCHAR(15)=NULL  
,@CRZipCodeID INT = 0  
   
,@IsEquipmentNeeded BIT = 0  
,@EquipmentDetail VARCHAR(MAX) = NULL  
,@PassthroughDetails VARCHAR(1000)=NULL  
  
,@ContractorCompanyName VARCHAR(100)=NULL  
,@ContractorAddress VARCHAR(200)=NULL  
,@ContractorZipcode VARCHAR(15)=NULL   
,@ContractorZipcodeID INT = 0   
,@ContractorContactName VARCHAR(100)=NULL  
,@ContractorContactEmail VARCHAR(255)=NULL  
,@ContractorCompanyContactNumber VARCHAR(20)=NULL  
,@ContractorCompanyEIN VARCHAR(50)=NULL  
,@ContractorContactNumber VARCHAR(20)=NULL   
,@ContractorDesignation VARCHAR(50)=NULL  
  
,@ActualWorkOrderText VARCHAR(MAX)=NULL  
,@CreatedOrModifiedBy INT=0  
,@CompanyID TINYINT=0  
,@IsSushineApplicable INT=0  
,@IsWorkingOffSiteOrOnSite BIT=0  
,@BackGroundClearanceDate DATETIME=NULL  
,@IsSendRegularUpdatesToVms BIT=NULL  
,@InsZipcodeID int = 0  
AS  
BEGIN  
 BEGIN TRY  
 SET NOCOUNT ON;  
   
  DECLARE @BGDCID INT=0  
  IF (@ApplicableSSN='')  
   BEGIN  
    SET @ApplicableSSN=NULL  
   END  
  IF (@HiringBackgroundAndDrugCheckStatus='')  
   BEGIN  
    SET @HiringBackgroundAndDrugCheckStatus=NULL  
   END  
  
  IF (@AlternateName is null)  
   BEGIN  
    SET @AlternateName = ''  
   END  
  
  IF (@ApplicableSSN IS NULL AND @HiringBackgroundAndDrugCheckStatus IS NULL)  
   BEGIN  
    SET @OfferAcceptedID=0  
   END  
  IF(@OfferAcceptedID<>0)  
   BEGIN  
    IF(NOT EXISTS(SELECT 1 FROM HiringBackgroundAndDrugCheck WITH(NOLOCK) WHERE OfferAcceptedID=@OfferAcceptedID AND CompanyID=@CompanyID))  
     BEGIN  
      INSERT INTO HiringBackgroundAndDrugCheck(  
        OfferAcceptedID,ApplicableSSN,HiringBackgroundAndDrugCheckStatus,BackgroundComment,CompanyID,CreatedBy,CreatedDate,BackGroundClearanceDate)  
       VALUES (@OfferAcceptedID,@ApplicableSSN,@HiringBackgroundAndDrugCheckStatus,@BackgroundComment, @CompanyID,@CreatedOrModifiedBy,GETDATE(),@BackGroundClearanceDate)  
      SET @BGDCID = IDENT_CURRENT('HiringBackgroundAndDrugCheck')  
     END  
    ELSE  
     BEGIN  
      SELECT @BackgroundAndDrugCheckID=BackgroundAndDrugCheckID FROM HiringBackgroundAndDrugCheck WITH(NOLOCK)   
       WHERE OfferAcceptedID=@OfferAcceptedID AND CompanyID=@CompanyID  
  
      UPDATE HiringBackgroundAndDrugCheck SET OfferAcceptedID=@OfferAcceptedID  
       ,ApplicableSSN=@ApplicableSSN  
       ,HiringBackgroundAndDrugCheckStatus=@HiringBackgroundAndDrugCheckStatus  
       ,BackgroundComment=@BackgroundComment  
       ,ModifiedBy=@CreatedOrModifiedBy  
       ,ModifiedDate=GETDATE()  
       ,BackGroundClearanceDate=@BackGroundClearanceDate  
      WHERE BackgroundAndDrugCheckID=@BackgroundAndDrugCheckID   
       AND CompanyID=@CompanyID  
      
      SET @BGDCID = @BackgroundAndDrugCheckID  
     END       
   END    
  
 IF @BGDCID<>0  
  BEGIN  
   --DRUGTEST  
   IF NOT EXISTS(SELECT  1 FROM DrugTest WITH (NOLOCK) WHERE BackgroundAndDrugCheckID=@BGDCID AND CompanyID=@CompanyID)  
    BEGIN  
     INSERT INTO DrugTest(BackgroundAndDrugCheckID,DrugSpecimenNumber,LaboratoryName,DrugTestComment,CompanyID)  
      VALUES(@BGDCID,@DrugSpecimenNumber,@LaboratoryName,@DrugTestComment,@CompanyID)  
    END  
   ELSE  
    BEGIN  
     UPDATE  DrugTest SET DrugSpecimenNumber=@DrugSpecimenNumber  
     ,LaboratoryName=@LaboratoryName  
     ,DrugTestComment=@DrugTestComment  
      WHERE BackgroundAndDrugCheckID= @BGDCID AND CompanyID=@CompanyID  
    END  
   --END DRUGTEST  
     
   --AlternatePointOfContact  
   IF NOT EXISTS(SELECT  1 FROM AlternatePointOfContact WITH (NOLOCK) WHERE BackgroundAndDrugCheckID=@BGDCID AND CompanyID=@CompanyID)  
    BEGIN  
     INSERT INTO AlternatePointOfContact(ContactName,ContactNumber,Email,RelationshipOfContact,BackgroundAndDrugCheckID,CompanyID)  
      VALUES(@AlternateName,@AlternateContact,@AlternateEmail,@RelationshipOfContact,@BGDCID,@CompanyID)  
    END  
   ELSE  
    BEGIN  
     UPDATE  AlternatePointOfContact SET ContactName=@AlternateName   
     ,ContactNumber=@AlternateContact  
     ,Email=@AlternateEmail  
     ,RelationshipOfContact=@RelationshipOfContact  
      WHERE BackgroundAndDrugCheckID= @BGDCID AND CompanyID=@CompanyID  
    END  
   --END AlternatePointOfContact  
  
   --NursingInformation  
   IF(@IsRegisteredNurse=1)  
    BEGIN  
     IF NOT EXISTS(SELECT  1 FROM NursingInformation WITH (NOLOCK) WHERE BackgroundAndDrugCheckID=@BGDCID AND CompanyID=@CompanyID)  
      BEGIN  
       INSERT INTO NursingInformation(IsRegisteredNurse,LicenseNumber,LicenseExpirationDate,BackgroundAndDrugCheckID,CompanyID)  
        VALUES(@IsRegisteredNurse,@LicenseNumber,@LicenseExpirationDate,@BGDCID,@CompanyID)  
      END  
     ELSE  
      BEGIN  
       UPDATE  NursingInformation SET IsRegisteredNurse=@IsRegisteredNurse  
       ,LicenseNumber=@LicenseNumber  
       ,LicenseExpirationDate=@LicenseExpirationDate  
        WHERE BackgroundAndDrugCheckID= @BGDCID AND CompanyID=@CompanyID  
      END  
    END     ELSE  
    BEGIN  
     DELETE FROM NursingInformation WHERE BackgroundAndDrugCheckID=@BGDCID AND CompanyID=@CompanyID  
    END  
   --END NursingInformation  
     
   --AdmittedToCrime  
   --DECLARE @CRZIPCodeID int=NULL  
   IF(@CRZIPCodeID = 0)  
    BEGIN  
     SELECT @CRZIPCodeID=ZIPCodeID FROM ZIPCodeMaster WITH(NOLOCK) WHERE ZIPCode=@CRZIPCode AND CompanyID=@CompanyID  
    END  
   IF(@CRZIPCodeID = 0)  
    BEGIN  
     SET @CRZIPCodeID =NULL  
    END  
   DECLARE @AdmittedToCrimeID int=0  
   IF NOT EXISTS(SELECT  1 FROM AdmittedToCrime WITH (NOLOCK) WHERE BackgroundAndDrugCheckID=@BGDCID AND CompanyID=@CompanyID)  
    BEGIN  
     INSERT INTO AdmittedToCrime(IsAdmittedToCrime,BackgroundAndDrugCheckID,Address1,ZIPCodeID,CompanyID)  
      VALUES(@IsAdmittedToCrime,@BGDCID,@CRAddress,@CRZIPCodeID,@CompanyID)  
     SET @AdmittedToCrimeID= IDENT_CURRENT('AdmittedToCrime')       
    END  
   ELSE  
    BEGIN       
     UPDATE  AdmittedToCrime SET IsAdmittedToCrime=@IsAdmittedToCrime  
      ,Address1=@CRAddress  
      ,ZIPCodeID=@CRZIPCodeID  
      WHERE BackgroundAndDrugCheckID= @BGDCID AND CompanyID=@CompanyID  
    END  
   --END AdmittedToCrime   
  
   --Equipment Tracking Information     
   DECLARE @EquipmentTrackingInformationID int=0  
   IF NOT EXISTS(SELECT  1 FROM EquipmentTrackingInformation WITH (NOLOCK) WHERE BackgroundAndDrugCheckID=@BGDCID AND CompanyID=@CompanyID)  
    BEGIN  
     INSERT INTO EquipmentTrackingInformation(IsEquipmentNeeded,EquipmentDetail, BackgroundAndDrugCheckID,CompanyID)  
      VALUES(@IsEquipmentNeeded,@EquipmentDetail,@BGDCID,@CompanyID)  
     SET @EquipmentTrackingInformationID= IDENT_CURRENT('EquipmentTrackingInformation')       
    END  
   ELSE  
    BEGIN       
     UPDATE  EquipmentTrackingInformation   
      SET IsEquipmentNeeded=@IsEquipmentNeeded  
       ,EquipmentDetail=@EquipmentDetail        
      WHERE BackgroundAndDrugCheckID= @BGDCID AND CompanyID=@CompanyID  
    END  
   --END Equipment Tracking Information  
  
  
   --CandidateCompany  
   --DECLARE @CCZIPCodeID INT=NULL  
   IF(@ContractorZipcodeID = 0)  
    BEGIN  
     SELECT @ContractorZipcodeID=ZIPCodeID FROM ZIPCodeMaster WITH(NOLOCK) WHERE ZIPCode=@ContractorZipcode AND CompanyID=@CompanyID  
    END  
   IF(@ContractorZipcodeID = 0)  
    BEGIN  
     SET @ContractorZipcodeID =NULL  
    END  
  
  
   DECLARE @CandidateCompanyID INT=0  
   IF NOT EXISTS(SELECT  1 FROM CandidateCompany WITH (NOLOCK) WHERE BackgroundAndDrugCheckID=@BGDCID AND CompanyID=@CompanyID)  
    BEGIN  
     INSERT INTO CandidateCompany(CandidateCompanyName,CompanyContactNumber,CompanyEIN,Address1,ZIPCodeID,BackgroundAndDrugCheckID,CompanyID)  
       VALUES(@ContractorCompanyName,@ContractorCompanyContactNumber,@ContractorCompanyEIN,@ContractorAddress,@ContractorZipcodeID,@BGDCID,@CompanyID)  
       SET @CandidateCompanyID= IDENT_CURRENT('CandidateCompany')  
     IF @CandidateCompanyID<>0  
      BEGIN  
       INSERT INTO CandidateCompanyContact(ContactEmail,ContactName,ContactNumber,Designation,CandidateCompanyID,CompanyID)  
        VALUES(@ContractorContactEmail,@ContractorContactName,@ContractorContactNumber,@ContractorDesignation,@CandidateCompanyID,@CompanyID)  
      END  
    END  
   ELSE  
    BEGIN  
     UPDATE CandidateCompany SET CandidateCompanyName=@ContractorCompanyName  
       ,CompanyContactNumber=@ContractorCompanyContactNumber  
       ,CompanyEIN=@ContractorCompanyEIN  
       ,Address1=@ContractorAddress  
       ,ZIPCodeID=@ContractorZipcodeID  
       WHERE BackgroundAndDrugCheckID=@BGDCID AND CompanyID=@CompanyID  
        
      SELECT @CandidateCompanyID=CandidateCompanyID FROM  CandidateCompany WITH(NOLOCK)  
         WHERE BackgroundAndDrugCheckID=@BGDCID AND CompanyID=@CompanyID  
      IF @CandidateCompanyID<>0  
       BEGIN  
        UPDATE  CandidateCompanyContact SET ContactEmail=@ContractorContactEmail  
         ,ContactName=@ContractorContactName  
         ,ContactNumber=@ContractorContactNumber  
         ,Designation=@ContractorDesignation  
         WHERE CandidateCompanyID=@CandidateCompanyID AND CompanyID=@CompanyID  
       END  
       
    END  
   --END CandidateCompany  
     
   --PassthroughDetail  
   IF NOT EXISTS(SELECT  1 FROM PassthroughDetail WITH (NOLOCK) WHERE BackgroundAndDrugCheckID=@BGDCID AND CompanyID=@CompanyID)  
    BEGIN  
     INSERT INTO PassthroughDetail(PassthroughDetails,BackgroundAndDrugCheckID,CompanyID)  
     VALUES(@PassthroughDetails,@BGDCID,@CompanyID)  
    END  
   ELSE  
    BEGIN  
     UPDATE  PassthroughDetail SET PassthroughDetails=@PassthroughDetails  
      WHERE BackgroundAndDrugCheckID= @BGDCID AND CompanyID=@CompanyID  
    END  
   --END PassthroughDetail   
  
   --ActualWorkOrder  
   IF NOT EXISTS(SELECT  1 FROM ActualWorkOrder WITH (NOLOCK) WHERE BackgroundAndDrugCheckID=@BGDCID AND CompanyID=@CompanyID)  
    BEGIN  
     INSERT INTO ActualWorkOrder(ActualWorkOrderText,BackgroundAndDrugCheckID,CompanyID)  
     VALUES(@ActualWorkOrderText,@BGDCID,@CompanyID)  
    END  
   ELSE  
    BEGIN  
     IF @ActualWorkOrderText IS NOT NULL AND @ActualWorkOrderText<>''  
      BEGIN  
       UPDATE  ActualWorkOrder SET ActualWorkOrderText=@ActualWorkOrderText  
        WHERE BackgroundAndDrugCheckID= @BGDCID AND CompanyID=@CompanyID  
      END  
    END  
   --END ActualWorkOrder   
  END  
  
 --Upadate Rate Info  
 IF @OfferAcceptedID>0  
  BEGIN  
   UPDATE OfferAcceptedMaster   
    SET PayRateToCandidate=@PayRateToCandidate  
     ,BillRateFromClient=@BillRateFromClient  
     ,PayRateTypeID=@PayRateTypeID  
     ,OverTimeBillRate=@OverTimeBillRate  
     ,ActualBillRate=@ActualBillRate       
     ,Comment=@Comments  
     ,OfferAcceptedStartDate=@OfferAcceptedStartDate  
     ,OfferAcceptedEndDate=@OfferAcceptedEndDate  
     ,IsWorkingOffsiteOrOnSite=@IsWorkingOffSiteOrOnSite  
    WHERE OfferAcceptedID=@OfferAcceptedID AND CompanyID=@CompanyID  
     
   IF NOT EXISTS(SELECT 1 FROM OfferAcceptedCommentTxn WITH(NOLOCK) WHERE OfferAcceptedID=@OfferAcceptedID AND CompanyID=@CompanyID and Comments=@Comments) AND @Comments IS NOT NULL  
    BEGIN  
     INSERT INTO  OfferAcceptedCommentTxn(Comments,OfferAcceptedID,CreatedBy,CreatedDate,CompanyID)  
     VALUES(@Comments,@OfferAcceptedID,@CreatedOrModifiedBy,GETDATE(),@CompanyID)  
    END  
  END  
  
 --update Candidate  
 IF @CandidateID>0  
  BEGIN  
  
   IF (EXISTS(Select 1 from vw_HiredCandidateList Vw WITH(NOLOCK) WHERE VW.CandidateID = @CandidateID))  
    BEGIN  
      
    IF(@InsZipcodeID= 0)  
     BEGIN   
    Select top 1 @InsZipcodeID = ZipcodeID  FROM ZIPCodeMaster WITH(NOLOCK) WHERE   
    ZIPCode = @InsZipcode AND CompanyID=@CompanyID   
     END    
  
     INSERT INTO HiredCandidateLog(CandidateID  
     ,Birthdate,Address1,Address2,Zipcode,DegreeName  
     ,InstitutionName,EducationDetails,PassingYear,IsGraduate,Major  
     ,Minor,EduAddress1,ZIPCodeID,VisaID,VisaNote,VisaExpiryDate  
     ,FromTab,CreatedBy,CreatedDate)  
     Values(@CandidateID  
     ,convert(varchar(20),@Birthdate),@CandidateAddress1,@CandidateAddress2,@CandidateZIPCode  
     ,@DegreeName,@InstitutionName,@EducationDetails,@PassingYear,@IsGraduate,@EduMajor  
     ,@EduMinor,@InsAddress,@InsZipcodeID,NULL,NULL,NULL,'BackGroundTab',@CreatedOrModifiedBy,GETDATE())  
    END  
  
    --CAB 11432  
    DECLARE @ExistingSSN NVARCHAR(250);  
    SELECT @ExistingSSN = SSN   
    FROM CandidateMaster   
    WHERE CandidateID = @CandidateID;  
      
    IF (DBO.AESDecrypt(@ExistingSSN) <> DBO.AESDecrypt(@ApplicableSSN))  
    BEGIN  
        EXEC dbo.Beta_USP_LogCandidateSSNDiscrepancy   
            @CandidateID = @CandidateID,   
            @PreviousSSN = @ExistingSSN,   
            @NewSSN = @ApplicableSSN,   
            @EntryStage = 'BGCheck Details',   
            @CreatedBy = @CreatedOrModifiedBy;    
    END  
  
   UPDATE [dbo].[CandidateMaster]  
    SET Prefix = RTRIM(LTRIM(@Prefix))  
     ,FirstName = RTRIM(LTRIM(@FirstName))  
     ,MiddleName = RTRIM(LTRIM(@MiddleName))  
     ,LastName = RTRIM(LTRIM(@LastName))  
     ,SSN = RTRIM(LTRIM(@ApplicableSSN))  
     ,Birthdate = @Birthdate       
     ,Email = RTRIM(LTRIM(LOWER(@Email)))  
     ,ProfileUpdatedOn = GETDATE()  
     ,Home = @Home  
     ,Mobile = @Mobile  
     ,WORK = @Work  
     ,WorkExt = @WorkExt  
     ,ModifiedBy = @CreatedOrModifiedBy  
     ,ModifiedDate = GETDATE()  
     ,CompanyID=@CompanyID  
    WHERE CandidateID = @CandidateID  
  
    --Address Master  
    DECLARE @CAddressID INT=0  
      
    SELECT @CAddressID=AddressID   
     FROM CandidateContactTxn WITH(NOLOCK)  
      WHERE CandidateID = @CandidateID AND CompanyID=@CompanyID  
    IF(@CandidateZIPCodeID= 0)  
     BEGIN    
      SELECT TOP 1 @CandidateZIPCodeID = ZIPCodeID FROM ZIPCodeMaster WITH (NOLOCK)   
      WHERE  ZIPCode = RTRIM(LTRIM(@CandidateZIPCode))     
     END  
            
    IF(@CandidateZIPCodeID > 0)   
     BEGIN    
      IF @CAddressID=0  
        BEGIN  
        INSERT INTO [dbo].[AddressMaster](Address1,Address2,ZIPCodeID,CompanyID)  
         VALUES ( RTRIM(LTRIM(@CandidateAddress1)),RTRIM(LTRIM(@CandidateAddress2)),@CandidateZIPCodeID,@CompanyID)   
        SET @CAddressID=IDENT_CURRENT('AddressMaster')   
        IF @CAddressID > 0   
         BEGIN  
          INSERT INTO  CandidateContactTxn(AddressID,CandidateID,CompanyID )  
          VALUES(@CAddressID,@CandidateID,@CompanyID )  
         END   
        END  
       ELSE  
        BEGIN  
         UPDATE [dbo].[AddressMaster]   
          SET Address1 = RTRIM(LTRIM(@CandidateAddress1))   
           ,Address2 = RTRIM(LTRIM(@CandidateAddress2))   
           ,ZIPCodeID = @CandidateZIPCodeID  
           ,CompanyID=@CompanyID  
          WHERE  AddressID = @CAddressID        
        END  
     END  
    ELSE  
     BEGIN  
      DELETE FROM CandidateContactTxn WHERE CandidateID =@CandidateID  
      DELETE FROM AddressMaster WHERE AddressID = @CAddressID  
     END  
      
   
   -- Ensure @ResumeID exists and is valid
	DECLARE @ResumeID INT = NULL;

	SELECT TOP 1 @ResumeID = ResumeID
	FROM CandidateResume WITH (NOLOCK)
	WHERE CandidateID = @CandidateID
	  AND CompanyID = @CompanyID;    -- include CompanyID to avoid ambiguity


	IF @ResumeID IS NULL OR @ResumeID = 0
	BEGIN
	    INSERT INTO CandidateResume (CandidateID, CompanyID, CreatedDate)
	    VALUES (@CandidateID, @CompanyID, GETDATE());
	
	    -- Use SCOPE_IDENTITY to get the inserted id
	    SET @ResumeID = CAST(SCOPE_IDENTITY() AS INT);
	END 
	
   EXEC [Beta_usp_IU_ResumeEducation]  
   -- Add the parameters for the stored procedure here    
      @DegreeName=@DegreeName  
     ,@InstitutionName=@InstitutionName  
     ,@EducationDetails=@EducationDetails  
     ,@PassingYear=@PassingYear  
     ,@ResumeID=@ResumeID  
     ,@IsGraduate=@IsGraduate  
     ,@Major=@EduMajor  
     ,@Minor=@EduMinor  
     ,@Address1=@InsAddress  
     ,@Address2=NULL  
     ,@ZIPCode=@InsZipcode  
     ,@AddressID=0     
     ,@CompanyID=@CompanyID  
     ,@IsUpdatefromBackground = 1  
     ,@ZIPCodeID = @InsZipcodeID  

   IF(@MedicalDegree<>'')  
   BEGIN  
    IF EXISTS(SELECT ResumeID FROM ResumeEducation WITH(NOLOCK))   
     UPDATE ResumeEducation Set MedicalDegree=@MedicalDegree where ResumeID = @ResumeID  
   END  
  
   DECLARE @SunshineFlag INT=0  
   SET @SunshineFlag= 22 -- (SELECT FlagID FROM FlagMaster WITH(NOLOCK) WHERE FlagName='SunshineAct Applicable')  
     
   IF(@IsSushineApplicable=1)  
   BEGIN  
    IF EXISTS(select SunshineActID from EmploymentSunshineAct WITH(NOLOCK) WHERE CandidateID=@CandidateID)  
    BEGIN  
     INSERT INTO CandidateFlag(CandidateID,FlagID,Comment,UserId,CreatedDate,CompanyID)VALUES(@CandidateID,@SunshineFlag,'SunshineAct Applicable',@CreatedOrModifiedBy,GETDATE(),@CompanyID)  
    END   
   END  
   ELSE   
   BEGIN  
    DELETE FROM CandidateFlag WHERE FlagID=@SunshineFlag AND CandidateID=@CandidateID  
   END  
      
  
  END  
 --end of update candidate  
  
 --update requirement  
   
 IF @RequirementID>0  
  BEGIN     
   UPDATE  RequirementMaster  
      SET RequirementCode=@RequirementCode,  
       RequirementOpenDate = @RequirementOpenDate,   
       RequirementCloseTentativeDate = @RequirementCloseTentativeDate,   
       RequirementDuration = @RequirementDuration,   
       ClientJobTitle=@ClientJobTitle,  
       IsRemoteLocation=@IsRemoteLocation,  
       IsDOTPosition=@IsDOTPosition,  
       ModifiedBy = @CreatedOrModifiedBy,  
       ModifiedDate = GETDATE()  
     WHERE  RequirementID = @RequirementID AND CompanyID=@CompanyID  
  
     
   --Req Location   
   EXEC dbo.Beta_USP_IU_RequirementLocation    
    @ReqAddress1  
    ,NULL  
    ,@ReqZIPCode  
    ,@ZIPCodeID  
    ,@RequirementID  
    ,@IsRemoteLocation  
    ,@CompanyID   
     
   ------add/update Usp_IU_RequirementVMSManager  
   EXEC Beta_Usp_IU_RequirementVMSManager @RequirementID  
    ,@VMSManagerID  
    ,@CompanyID   
    ,@IsSendRegularUpdatesToVms  
     
     
  
   ----add/update usp_Requirement_HiringManager  
   EXEC Beta_usp_IU_Requirement_HiringManager  @RequirementID  
    ,@HiringManagerID  
    ,@CompanyID    
   
   --------add/update usp_Requirement_SubClient  
   EXEC Beta_usp_IU_Requirement_SubClient  @RequirementID  
    ,@SubClientID  
    ,@CompanyID   
  END  
 --end of requirement  
  
 select @BGDCID as BGDCID  
   
 END TRY         
    BEGIN CATCH  
    EXEC dbo.uspErrorHandling   
 END CATCH;  
END

GO

