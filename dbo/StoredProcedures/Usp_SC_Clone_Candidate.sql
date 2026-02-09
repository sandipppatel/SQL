  
    
      
CREATE PROCEDURE [dbo].[Usp_SC_Clone_Candidate]      
-- =============================================      
-- Author:  Karan Shah      
-- Create date: 2025-12-07      
-- Description: clone the candidate data      
-- EXEC Usp_SC_Clone_Candidate       
-- SELECT * FROM CandidateMaster WHERE EMAIL = 'suchit-y2@yopmail.com' AND LinkID = '1B8FB715-6496-42F8-82E7-C62BEB18B327'       
-- DELETE FROM CandidateMaster WHERE EMAIL = 'suchit-y2@yopmail.com'      
-- =============================================      
@LinkID AS UNIQUEIDENTIFIER = NULL,      
@FirstName AS VARCHAR(50) = NULL,      
@MiddleName AS VARCHAR(50) = NULL,      
@LastName AS VARCHAR(50) = NULL,      
@Email AS VARCHAR(255) = NULL,      
@PasswordHashEncoded AS VARCHAR(MAX) = NULL,      
@Salt AS VARBINARY = NULL,      
@Mobile AS VARCHAR(15) = NULL,      
@CandidateCode AS VARCHAR(10) = NULL,      
@Prefix VARCHAR(10) = NULL,      
@SSN VARCHAR(250) = NULL,      
@Relocation BIT = NULL,      
@OtherPhoneNumber VARCHAR(15) = NULL,      
@EmployeeSID VARCHAR(100) = NULL,      
@CandidateSourceMasterID INT = NULL,      
@CandidateSourceTxnID INT = NULL,      
@OtherCandidateSource VARCHAR(200) = NULL,      
@OtherClientJobRestrictTime DATETIME = NULL,      
@WorkExperienceTypeID INT = NULL,      
@CandidateRegistrationSourceMasterId INT = NULL,      
@Over18Age BIT = NULL,      
@SSNText VARCHAR(250) = NULL,      
@IsMemberOfMedicalProgram BIT = NULL,      
@IsRangamDirectContact BIT = NULL,      
@CountryName VARCHAR(100) = NULL,      
@CityName VARCHAR(100) = NULL,      
@CompanyID INT = 1,    
@CPI_LinkID AS UNIQUEIDENTIFIER = NULL,      
@CPI_FileName VARCHAR(300) = NULL,      
@CPI_FileExtension VARCHAR(10) = NULL,      
@CPI_FileType VARCHAR(255) = NULL,      
@CPI_FileContent VARBINARY(MAX) = NULL,      
@CPI_FilePath VARCHAR(MAX) = NULL,      
@CPC_LinkID UNIQUEIDENTIFIER = NULL,      
@CPC_IsEmail BIT = NULL,      
@CPC_IsPhone BIT = NULL,      
@CPC_IsOther BIT = NULL,      
@CPC_OtherText VARCHAR(50) = NULL,      
@CPC_AlternativeContactInfo VARCHAR(100) = NULL,      
@CPC_IsSMS BIT = NULL,      
@CAPC_LinkID UNIQUEIDENTIFIER = NULL,      
@CAPC_ContactName VARCHAR(100) = NULL,      
@CAPC_ContactNumber VARCHAR(20) = NULL,      
@CAPC_RelationshipOfContact VARCHAR(50) = NULL,      
@CVDT_LinkID UNIQUEIDENTIFIER = NULL,      
@CVDT_DisabilityID INT = NULL,      
@CVDT_SupportContactName VARCHAR(50) = NULL,      
@CVDT_SupportContactPhone VARCHAR(20) = NULL,      
@CVDT_Relationship VARCHAR(50) = NULL,      
@CVDT_SupportContactEmail VARCHAR(255) = NULL,      
@CVDT_IsAuthorizeToDiscuss BIT = NULL,      
@CVDT_VeteranDisclosureID BIT = NULL,      
@CJSP_LinkID UNIQUEIDENTIFIER = NULL,      
@CJSP_JobSearchPriorityID INT = NULL,      
@CT_LinkID UNIQUEIDENTIFIER = NULL,      
@CT_TravelID INT = NULL,      
@CT_IsRelyOnPublicTransportation BIT = NULL       
      
AS      
BEGIN      
 SET NOCOUNT ON;      
 BEGIN TRY      
  DECLARE @CandidateID AS INT;
  DECLARE @CandidateID_14 AS INT;   
      
  -- Check if the temporary table exists      
  IF OBJECT_ID('tempdb..#TempCandidateID') IS NOT NULL      
  BEGIN      
   DROP TABLE #TempCandidateID;      
  END;      
      
  -- Create a temporary table to capture the result      
  CREATE TABLE #TempCandidateID (      
   CandidateID INT      
  ); 
  
  -- Create a temporary table to capture the result      
  CREATE TABLE #TempCandidateID_14 (      
   CandidateID INT      
  ); 
      
  -- Execute the stored procedure and capture the result      
  INSERT INTO #TempCandidateID (CandidateID)      
  EXEC Beta_usp_IsExist_CandidateWithCompany @Email = @Email      
            ,@Phone = @Mobile  
   ,@CompanyID=@CompanyID;  

  -- Execute the stored procedure and capture the result      
  INSERT INTO #TempCandidateID_14 (CandidateID)      
  EXEC Beta_usp_IsExist_CandidateWithCompany @Email = @Email      
            ,@Phone = @Mobile  
   ,@CompanyID=14; 
      
  -- Retrieve the value from the temporary table      
  SELECT      
   @CandidateID = CandidateID      
  FROM #TempCandidateID;  
  
  -- Retrieve the value from the temporary table      
  SELECT      
   @CandidateID_14 = CandidateID      
  FROM #TempCandidateID_14;  
      
  -- Drop the temporary table      
  IF OBJECT_ID('tempdb..#TempCandidateID') IS NOT NULL      
  BEGIN      
   DROP TABLE #TempCandidateID;      
  END;      
 
  -- Drop the temporary table      
  IF OBJECT_ID('tempdb..#TempCandidateID_14') IS NOT NULL      
  BEGIN      
   DROP TABLE #TempCandidateID_14;      
  END;  
      
  -- ================================================================================      
  -- Candidate Master      
  -- ================================================================================      
  IF (ISNULL(@CandidateID_14,0) = 0)      
  BEGIN      
        RETURN;
  END    
      
  DECLARE @CountryID AS INT;      
  DECLARE @CityID AS INT;      
      
  SELECT      
   @CountryID = CountryID      
  FROM CountryMaster WITH (NOLOCK)      
  WHERE CountryName = @CountryName;      
      
  SELECT      
   @CityID = CityID      
  FROM CityMaster WITH (NOLOCK)      
  WHERE CityName = @CityName;      
      
      
  IF (1 = 1)      
  BEGIN      
   INSERT INTO CandidateMaster (CompanyID, LinkID, FirstName, MiddleName, LastName, Email,      
   PasswordHashEncoded, Salt, Mobile, CandidateCode,      
   CountryID, CityID, Prefix, SSN, Relocation, OtherPhoneNumber, EmployeeSID,      
   CandidateSourceMasterID, CandidateSourceTxnID, OtherCandidateSource, OtherClientJobRestrictTime,      
   WorkExperienceTypeID, CandidateRegistrationSourceMasterId, Over18Age, SSNText, IsMemberOfMedicalProgram      
   , IsRangamDirectContact, ProfileUpdatedOn)      
    VALUES (14, @LinkID, @FirstName, @MiddleName, @LastName, @Email, @PasswordHashEncoded, @Salt, @Mobile, @CandidateCode, @CountryID, @CityID, @Prefix, @SSN, @Relocation, @OtherPhoneNumber, @EmployeeSID, @CandidateSourceMasterID, @CandidateSourceTxnID, @OtherCandidateSource, @OtherClientJobRestrictTime, @WorkExperienceTypeID, @CandidateRegistrationSourceMasterId, @Over18Age, @SSNText, @IsMemberOfMedicalProgram, @IsRangamDirectContact, GETDATE());      
      
      
   SET @CandidateID_14 = IDENT_CURRENT('CandidateMaster');    
   INSERT INTO CandidateRangamworksTxn(CandidateID,CompanyID,CreatedDate)  
   VALUES(@CandidateID_14,14,GETDATE())  
  END;      
  --ELSE      
  --IF EXISTS (SELECT TOP 1      
  --   CandidateID      
  --  FROM CandidateMaster WITH (NOLOCK)      
  --  WHERE LinkID = @LinkID)      
  --BEGIN      
  -- UPDATE CandidateMaster      
  -- SET FirstName = @FirstName      
  --    ,MiddleName = @MiddleName      
  --    ,LastName = @LastName      
  --    ,Email = @Email      
  --    ,PasswordHashEncoded = @PasswordHashEncoded      
  --    ,Salt = @Salt      
  --    ,Mobile = @Mobile      
  --    ,CandidateCode = @CandidateCode      
  --    ,CountryID = @CountryID      
  --    ,CityID = @CityID      
  --    ,Prefix = @Prefix      
  --    ,SSN = @SSN      
  --    ,Relocation = @Relocation      
  --    ,OtherPhoneNumber = @OtherPhoneNumber      
  --    ,EmployeeSID = @EmployeeSID      
  --    ,CandidateSourceMasterID = @CandidateSourceMasterID      
  --    ,CandidateSourceTxnID = @CandidateSourceTxnID      
  --    ,OtherCandidateSource = @OtherCandidateSource      
  --    ,OtherClientJobRestrictTime = @OtherClientJobRestrictTime      
  --    ,WorkExperienceTypeID = @WorkExperienceTypeID      
  --    ,CandidateRegistrationSourceMasterId = @CandidateRegistrationSourceMasterId      
  --    ,Over18Age = @Over18Age      
  --    ,SSNText = @SSNText      
  --    ,IsMemberOfMedicalProgram = @IsMemberOfMedicalProgram      
  --    ,IsRangamDirectContact = @IsRangamDirectContact      
  -- WHERE LinkID = @LinkID;      
  --END;      
         
    
    
  -- ================================================================================      
  -- Candidate Portal      
  -- ================================================================================   
  DECLARE @PortalID AS INT;  
  
  SET @PortalID = (SELECT TOP 1 CAST(KeyValue AS INT) FROM AppConfig WHERE KeyText = 'Portal.RangamWorks');  
  
   IF NOT EXISTS (SELECT TOP 1      
      CandidateID      
     FROM CandidatePortal WITH (NOLOCK)      
     WHERE CandidateID = @CandidateID_14 )   
    BEGIN   
  INSERT INTO [dbo].[CandidatePortal]  
             ([PortalName]             
             ,[CandidateID]              
             ,[CreatedDate]  
             ,[PortalNameID]             
             ,[CompanyID] )  
       VALUES  
             ('RangamWorks'  
             ,@CandidateID_14  
             ,GETDATE()  
             ,@PortalID  
             ,14);   
 END;  
 --ELSE  
 -- BEGIN  
 --  UPdate [dbo].[CandidatePortal]  
 --           SET [PortalName]='RangamWorks'             
 --            ,[PortalNameID]=   @PortalID          
 --           WHERE CandidateID=@CandidateID  
 -- END  
    
  -- ================================================================================      
  -- Candidate Profile Image      
  -- ================================================================================      
  IF (@CPI_FileContent IS NOT NULL)      
  BEGIN      
   IF NOT EXISTS (SELECT TOP 1      
      CandidateID      
     FROM CandidateProfileImage WITH (NOLOCK)      
     WHERE CandidateID = @CandidateID_14)      
   BEGIN      
      
    INSERT INTO CandidateProfileImage (CompanyID, LinkID, CandidateID, FileName, FileExtension, FileType, FileContent,      
    FilePath, CreatedDate)      
     VALUES (14, @CPI_LinkID, @CandidateID_14, @CPI_FileName, @CPI_FileExtension, @CPI_FileType, @CPI_FileContent, @CPI_FilePath, GETDATE());      
   END;      
   ELSE      
   IF EXISTS (SELECT TOP 1      
      CandidateID      
     FROM CandidateMaster WITH (NOLOCK)      
     WHERE LinkID = @LinkID
        AND CompanyID = 14 )      
   BEGIN      
      
    UPDATE CandidateProfileImage      
    SET FileName = @CPI_FileName      
       ,FileExtension = @CPI_FileExtension      
       ,FileType = @CPI_FileType      
       ,FileContent = @CPI_FileContent      
       ,FilePath = @CPI_FilePath      
       ,LinkID = @CPI_LinkID      
    WHERE CandidateID = @CandidateID_14
        AND @CompanyID = 14;      
   END;      
  END;      
      
  -- ================================================================================      
  -- Candidate Preferred Communication      
  -- ================================================================================      
  IF (@CPC_LinkID IS NOT NULL)      
  BEGIN      
   IF NOT EXISTS (SELECT TOP 1      
      CandidateID      
     FROM CandidatePreferredCommunication WITH (NOLOCK)      
     WHERE CandidateID = @CandidateID_14)      
   BEGIN      
      
    INSERT INTO CandidatePreferredCommunication (LinkID, CandidateID, IsEmail, IsPhone, IsOther, OtherText,      
    AlternativeContactInfo, IsSMS)      
     VALUES (@CPC_LinkID, @CandidateID_14, @CPC_IsEmail, @CPC_IsPhone, @CPC_IsOther, @CPC_OtherText, @CPC_AlternativeContactInfo, @CPC_IsSMS);      
   END;      
   ELSE      
   IF EXISTS (SELECT TOP 1      
      CandidateID      
     FROM CandidateMaster WITH (NOLOCK)      
     WHERE LinkID = @LinkID)      
   BEGIN      
      
    UPDATE CandidatePreferredCommunication      
    SET IsEmail = @CPC_IsEmail      
       ,IsPhone = @CPC_IsPhone      
       ,IsOther = @CPC_IsOther      
       ,OtherText = @CPC_OtherText      
       ,AlternativeContactInfo = @CPC_AlternativeContactInfo      
       ,IsSMS = @CPC_IsSMS      
       ,LinkID = @CPI_LinkID      
    WHERE CandidateID = @CandidateID_14;      
   END;      
  END;      
      
  -- ================================================================================      
  -- Candidate Alternate Point Of Contact      
  -- ================================================================================      
  IF (@CAPC_LinkID IS NOT NULL)      
  BEGIN      
   IF NOT EXISTS (SELECT TOP 1      
      CandidateID      
     FROM CandidateAlternatePointOfContact WITH (NOLOCK)      
     WHERE CandidateID = @CandidateID_14)      
   BEGIN      
      
    INSERT INTO CandidateAlternatePointOfContact (CompanyID, LinkID, CandidateID, ContactName, ContactNumber, RelationshipOfContact)      
     VALUES (14, @CAPC_LinkID, @CandidateID_14, @CAPC_ContactName, @CAPC_ContactNumber, @CAPC_RelationshipOfContact);      
   END;      
   ELSE      
   IF EXISTS (SELECT TOP 1      
      CandidateID      
     FROM CandidateMaster WITH (NOLOCK)      
     WHERE LinkID = @LinkID)      
   BEGIN      
      
    UPDATE CandidateAlternatePointOfContact      
    SET ContactName = @CAPC_ContactName      
       ,ContactNumber = @CAPC_ContactNumber      
       ,RelationshipOfContact = @CAPC_RelationshipOfContact      
       ,LinkID = @CPI_LinkID      
    WHERE CandidateID = @CandidateID_14;      
   END;      
  END;      
      
      
  -- ================================================================================      
  -- Candidate Voluntary Disclosure Transaction      
  -- ================================================================================      
  IF (@CVDT_LinkID IS NOT NULL)      
  BEGIN      
   IF NOT EXISTS (SELECT TOP 1      
      CandidateID      
     FROM CandidateVoluntaryDisclosureTxn WITH (NOLOCK)      
     WHERE CandidateID = @CandidateID_14)      
   BEGIN      
      
    INSERT INTO CandidateVoluntaryDisclosureTxn (CompanyID, LinkID, CandidateID, DisabilityID, SupportContactName, SupportContactPhone      
    , Relationship, SupportContactEmail, IsAuthorizeToDiscuss, VeteranDisclosureID)      
     VALUES (14, @CVDT_LinkID, @CandidateID_14, @CVDT_DisabilityID, @CVDT_SupportContactName, @CVDT_SupportContactPhone, @CVDT_Relationship, @CVDT_SupportContactEmail, @CVDT_IsAuthorizeToDiscuss, @CVDT_VeteranDisclosureID);      
   END;      
   ELSE      
   IF EXISTS (SELECT TOP 1      
      CandidateID      
     FROM CandidateMaster WITH (NOLOCK)      
     WHERE LinkID = @LinkID)      
   BEGIN      
      
    UPDATE CandidateVoluntaryDisclosureTxn      
    SET DisabilityID = @CVDT_DisabilityID      
       ,SupportContactName = @CVDT_SupportContactName      
       ,SupportContactPhone = @CVDT_SupportContactPhone      
       ,Relationship = @CVDT_Relationship      
       ,SupportContactEmail = @CVDT_SupportContactEmail      
       ,IsAuthorizeToDiscuss = @CVDT_IsAuthorizeToDiscuss      
       ,VeteranDisclosureID = @CVDT_VeteranDisclosureID      
       ,LinkID = @CVDT_LinkID      
    WHERE CandidateID = @CandidateID_14;      
   END;      
      
   IF (@CVDT_DisabilityID = 1)      
   BEGIN      
    Update CandidateMaster SET IsRAR = 1 WHERE CandidateID = @CandidateID_14;      
   END;      
  END;      
      
      
  -- ================================================================================      
  -- Candidate Job Search Priority      
  -- ================================================================================      
  IF (@CJSP_LinkID IS NOT NULL)      
  BEGIN      
   IF NOT EXISTS (SELECT TOP 1      
      CandidateID      
     FROM CandidateJobSearchPriority WITH (NOLOCK)      
     WHERE CandidateID = @CandidateID_14)      
   BEGIN      
      
    INSERT INTO CandidateJobSearchPriority (CompanyID, LinkID, CandidateID, JobSearchPriorityID)      
     VALUES (14, @CJSP_LinkID, @CandidateID_14, @CJSP_JobSearchPriorityID);      
   END;      
   ELSE      
   IF EXISTS (SELECT TOP 1      
      CandidateID      
     FROM CandidateMaster WITH (NOLOCK)      
     WHERE LinkID = @LinkID)      
   BEGIN      
      
    UPDATE CandidateJobSearchPriority      
    SET JobSearchPriorityID = @CJSP_JobSearchPriorityID      
       ,LinkID = @CJSP_LinkID      
    WHERE CandidateID = @CandidateID_14;      
   END;      
  END;      
      
  -- ================================================================================      
  -- Candidate Travel      
  -- ================================================================================      
  IF (@CT_LinkID IS NOT NULL)      
  BEGIN      
   IF NOT EXISTS (SELECT TOP 1      
      CandidateID      
     FROM CandidateTravel WITH (NOLOCK)      
     WHERE CandidateID = @CandidateID_14)      
   BEGIN      
      
    INSERT INTO CandidateTravel (CompanyID, LinkID, CandidateID, TravelID, IsRelyOnPublicTransportation)      
     VALUES (14, @CT_LinkID, @CandidateID_14, @CT_TravelID, @CT_IsRelyOnPublicTransportation);      
   END;      
   ELSE      
   IF EXISTS (SELECT TOP 1      
      CandidateID      
     FROM CandidateMaster WITH (NOLOCK)      
     WHERE LinkID = @LinkID)      
   BEGIN      
      
    UPDATE CandidateTravel      
    SET TravelID = @CT_TravelID      
       ,IsRelyOnPublicTransportation = @CT_IsRelyOnPublicTransportation      
       ,LinkID = @CT_LinkID      
    WHERE CandidateID = @CandidateID_14;      
   END;      
  END;      
      
  SELECT      
   @CandidateID_14;      
 END TRY      
 BEGIN CATCH      
  IF @@trancount > 0      
   ROLLBACK TRANSACTION;      
  EXEC uspErrorHandling;      
 END CATCH;      
 SET NOCOUNT OFF;      
END

GO

