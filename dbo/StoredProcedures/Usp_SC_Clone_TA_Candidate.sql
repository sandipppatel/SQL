  CREATE  PROCEDURE [dbo].[Usp_SC_Clone_TA_Candidate]     
        @CandidateID AS INT = 0,      
        @TalentChannelID INT = 0      
    /*      Author  : Shilpa                      
            Created On : 26/09/2025                     
            Description : SP Candidate clone with companyId 14 if applied for SA  job   and Vice varsa             
            Parameters : EXEC  [dbo].[Usp_SC_Clone_TA_Candidate] 2836027 ,2   */                  
AS      
        BEGIN      
                SET NOCOUNT ON;      
                     BEGIN TRY   
                        DECLARE     
  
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
                                                @CountryID  INT = 1,      
                                                @CityID  INT = 1,      
                                                @CPI_FileName VARCHAR(300) = NULL,      
                                                @CPI_FileExtension VARCHAR(10) = NULL,      
                                                @CPI_FileType VARCHAR(255) = NULL,      
                                                @CPI_FileContent VARBINARY(MAX) = NULL,      
                                                @CPI_FilePath VARCHAR(MAX) = NULL,      
                                                @CPC_IsEmail BIT = NULL,      
                                                @CPC_IsPhone BIT = NULL,      
                                                @CPC_IsOther BIT = NULL,      
                                                @CPC_OtherText VARCHAR(50) = NULL,      
                                                @CPC_AlternativeContactInfo VARCHAR(100) = NULL,      
                                                @CPC_IsSMS BIT = NULL,      
                                                @CAPC_ContactName VARCHAR(100) = NULL,      
                                                @CAPC_ContactNumber VARCHAR(20) = NULL,      
                                                @CAPC_RelationshipOfContact VARCHAR(50) = NULL,      
                                                @CVDT_DisabilityID INT = NULL,      
                                                @CVDT_SupportContactName VARCHAR(50) = NULL,      
                                                @CVDT_SupportContactPhone VARCHAR(20) = NULL,      
                                                @CVDT_Relationship VARCHAR(50) = NULL,      
                                                @CVDT_SupportContactEmail VARCHAR(255) = NULL,      
                                                @CVDT_IsAuthorizeToDiscuss BIT = NULL,      
                                                @CVDT_VeteranDisclosureID BIT = NULL,      
                                                @CJSP_JobSearchPriorityID INT = NULL,      
                                                @CT_TravelID INT = NULL,      
                                                @CT_IsRelyOnPublicTransportation BIT = NULL ,
                                                @CompanyID INT = 1
        SELECT      
       @FirstName = cm.FirstName      
      ,@MiddleName = cm.MiddleName      
      ,@LastName = cm.LastName      
      ,@Email = cm.Email      
      ,@PasswordHashEncoded = cm.PasswordHashEncoded      
      ,@Salt = cm.Salt      
      ,@Mobile = cm.Mobile      
      ,@CandidateCode = cm.CandidateCode      
      ,@Prefix = cm.Prefix      
      ,@SSN = cm.SSN      
      ,@Relocation = cm.Relocation      
      ,@OtherPhoneNumber = cm.OtherPhoneNumber      
      ,@EmployeeSID = cm.EmployeeSID      
      ,@OtherCandidateSource = cm.OtherCandidateSource      
      ,@OtherClientJobRestrictTime = cm.OtherClientJobRestrictTime      
      ,@WorkExperienceTypeID = cm.WorkExperienceTypeID      
      ,@CandidateRegistrationSourceMasterId = cm.CandidateRegistrationSourceMasterId      
      ,@Over18Age = cm.Over18Age      
      ,@SSNText = cm.SSNText      
      ,@IsMemberOfMedicalProgram = cm.IsMemberOfMedicalProgram      
      ,@IsRangamDirectContact = cm.IsRangamDirectContact      
        FROM CandidateMaster cm WITH (NOLOCK)      
       LEFT JOIN CountryMaster co WITH (NOLOCK)      
        ON cm.CountryID = co.CountryID      
       LEFT JOIN CityMaster ci WITH (NOLOCK)      
        ON cm.CityID = ci.CityID      
       WHERE CandidateID = @CandidateID ;
      
   SELECT      
       @CPI_FileName = FileName      
      ,@CPI_FileExtension = FileExtension      
      ,@CPI_FileType = FileType      
      ,@CPI_FileContent = FileContent      
      ,@CPI_FilePath = FilePath      
   FROM CandidateProfileImage WITH (NOLOCK)      
   WHERE CandidateID = @CandidateID ;      
      
   SELECT      
        @CPC_IsEmail = IsEmail      
      ,@CPC_IsPhone = IsPhone      
      ,@CPC_IsOther = IsOther      
      ,@CPC_OtherText = OtherText      
      ,@CPC_AlternativeContactInfo = AlternativeContactInfo      
      ,@CPC_IsSMS = IsSMS      
   FROM CandidatePreferredCommunication WITH (NOLOCK)      
   WHERE CandidateID = @CandidateID;      
      
   SELECT         
      @CAPC_ContactName = ContactName      
      ,@CAPC_ContactNumber = ContactNumber      
      ,@CAPC_RelationshipOfContact = RelationshipOfContact      
   FROM CandidateAlternatePointOfContact WITH (NOLOCK)      
   WHERE CandidateID = @CandidateID;      
      
      
   SELECT      
        @CVDT_DisabilityID = DisabilityID      
      ,@CVDT_SupportContactName = SupportContactName      
      ,@CVDT_SupportContactPhone = SupportContactPhone      
      ,@CVDT_Relationship = Relationship      
      ,@CVDT_SupportContactEmail = SupportContactEmail      
      ,@CVDT_IsAuthorizeToDiscuss = IsAuthorizeToDiscuss      
      ,@CVDT_VeteranDisclosureID = VeteranDisclosureID      
   FROM CandidateVoluntaryDisclosureTxn WITH (NOLOCK)      
   WHERE CandidateID = @CandidateID ;
      
   SELECT      
    @CJSP_JobSearchPriorityID = JobSearchPriorityID      
   FROM CandidateJobSearchPriority WITH (NOLOCK)      
   WHERE CandidateID = @CandidateID;      
      
   SELECT      
       @CT_TravelID = TravelID      
      ,@CT_IsRelyOnPublicTransportation = IsRelyOnPublicTransportation      
   FROM CandidateTravel WITH (NOLOCK)      
   WHERE CandidateID = @CandidateID;      
   
 Print    @FirstNAme
  DECLARE @newCandidateID AS INT;      
   SET @CompanyID = CASE 
                       WHEN @TalentChannelID = 2 THEN 14
                       WHEN @TalentChannelID = 3 THEN 1
                       ELSE @TalentChannelID
                        END;
      
  -- Check if the temporary table exists      
  IF OBJECT_ID('tempdb..#TempCandidateID') IS NOT NULL      
  BEGIN      
   DROP TABLE #TempCandidateID;      
  END;      
  -- Create a temporary table to capture the result      
  CREATE TABLE #TempCandidateID (CandidateID INT );      
      
  -- Execute the stored procedure and capture the result      
  INSERT INTO #TempCandidateID (CandidateID)      
  EXEC Beta_usp_IsExist_CandidateWithCompany @Email = @Email ,@Phone = @Mobile ,@CompanyID=@CompanyID;      
      
  -- Retrieve the value from the temporary table      
  SELECT   @newCandidateID = CandidateID  FROM #TempCandidateID;      
      
  -- Drop the temporary table      
  IF OBJECT_ID('tempdb..#TempCandidateID') IS NOT NULL      
  BEGIN      
   DROP TABLE #TempCandidateID;      
  END;      
  Print     @newCandidateID
  IF (@newCandidateID IS NULL)      
  BEGIN      
   SET @newCandidateID = 0;      
  END;      
          
     
   Print 'Candidate Master'     
   print @CompanyID
       
  IF (@newCandidateID = 0)
BEGIN
    IF NOT EXISTS (
        SELECT 1 
        FROM CandidateMaster WITH (NOLOCK) 
        WHERE CandidateID = @CandidateID 
          AND CompanyID = @CompanyID
    )
    BEGIN
    Print  'check'

        INSERT INTO CandidateMaster (
            CompanyID, FirstName, MiddleName, LastName, Email,
            PasswordHashEncoded, Salt, Mobile, CandidateCode,
            CountryID, CityID, Prefix, SSN, Relocation, OtherPhoneNumber, EmployeeSID,
            CandidateSourceMasterID, CandidateSourceTxnID, OtherCandidateSource, OtherClientJobRestrictTime,
            WorkExperienceTypeID, CandidateRegistrationSourceMasterId, Over18Age, SSNText, IsMemberOfMedicalProgram,
            IsRangamDirectContact, ProfileUpdatedOn
        )
        VALUES (
            @CompanyID, @FirstName, @MiddleName, @LastName, @Email,
            @PasswordHashEncoded, @Salt, @Mobile, @CandidateCode,
            @CountryID, @CityID, @Prefix, @SSN, @Relocation, @OtherPhoneNumber, @EmployeeSID,
            @CandidateSourceMasterID, @CandidateSourceTxnID, @OtherCandidateSource, @OtherClientJobRestrictTime,
            @WorkExperienceTypeID, @CandidateRegistrationSourceMasterId, @Over18Age, @SSNText, @IsMemberOfMedicalProgram,
            @IsRangamDirectContact, GETDATE()
        );

        SET @newCandidateID = SCOPE_IDENTITY();
         print @newCandidateID
    END
    ELSE
    BEGIN
        -- If no matching CandidateID with given CompanyID found
        SET @newCandidateID = 0; -- or handle as per business rule
    END
END

  ELSE      
  IF EXISTS (SELECT TOP 1  CandidateID  FROM CandidateMaster WITH (NOLOCK)  WHERE CandidateID = @newCandidateID)      
  BEGIN      
   UPDATE CandidateMaster      
   SET FirstName = @FirstName      
      ,MiddleName = @MiddleName      
      ,LastName = @LastName      
      ,Email = @Email      
      ,PasswordHashEncoded = @PasswordHashEncoded      
      ,Salt = @Salt      
      ,Mobile = @Mobile      
      ,CandidateCode = @CandidateCode      
      ,CountryID = @CountryID      
      ,CityID = @CityID      
      ,Prefix = @Prefix      
      ,SSN = @SSN      
      ,Relocation = @Relocation      
      ,OtherPhoneNumber = @OtherPhoneNumber      
      ,EmployeeSID = @EmployeeSID      
      ,CandidateSourceMasterID = @CandidateSourceMasterID      
      ,CandidateSourceTxnID = @CandidateSourceTxnID      
      ,OtherCandidateSource = @OtherCandidateSource      
      ,OtherClientJobRestrictTime = @OtherClientJobRestrictTime      
      ,WorkExperienceTypeID = @WorkExperienceTypeID      
      ,CandidateRegistrationSourceMasterId = @CandidateRegistrationSourceMasterId      
      ,Over18Age = @Over18Age      
      ,SSNText = @SSNText      
      ,IsMemberOfMedicalProgram = @IsMemberOfMedicalProgram      
      ,IsRangamDirectContact = @IsRangamDirectContact      
   WHERE CandidateID = @newCandidateID;      
  END;      
         
    
    
  
    
 -- -- ================================================================================      
 -- -- Candidate Profile Image      
 -- -- ================================================================================      
 -- IF (@CPI_FileContent IS NOT NULL)      
 -- BEGIN      
 --  IF NOT EXISTS (SELECT TOP 1      
 --     CandidateID      
 --    FROM CandidateProfileImage WITH (NOLOCK)      
 --    WHERE CandidateID = @newCandidateID)      
 --  BEGIN      
      
 --   INSERT INTO CandidateProfileImage (CompanyID,CandidateID, FileName, FileExtension, FileType, FileContent,      
 --   FilePath, CreatedDate)      
 --    VALUES (@CompanyID, @newCandidateID, @CPI_FileName, @CPI_FileExtension, @CPI_FileType, @CPI_FileContent, @CPI_FilePath, GETDATE());      
 --  END;      
 --  ELSE      
 --  IF EXISTS (SELECT TOP 1      
 --     CandidateID      
 --    FROM CandidateMaster WITH (NOLOCK)      
 --    WHERE CandidateID = @newCandidateID)      
 --  BEGIN      
      
 --   UPDATE CandidateProfileImage      
 --   SET FileName = @CPI_FileName      
 --      ,FileExtension = @CPI_FileExtension      
 --      ,FileType = @CPI_FileType      
 --      ,FileContent = @CPI_FileContent      
 --      ,FilePath = @CPI_FilePath      
 --   --   ,LinkID = @CPI_LinkID      
 --   WHERE CandidateID = @newCandidateID;      
 --  END;      
 -- END;      
      
 -- -- ================================================================================      
 -- -- Candidate Preferred Communication      
 -- -- ================================================================================      
 -- IF (@newCandidateID IS NOT NULL)      
 -- BEGIN      
 --  IF NOT EXISTS (SELECT TOP 1      
 --     CandidateID      
 --    FROM CandidatePreferredCommunication WITH (NOLOCK)      
 --    WHERE CandidateID = @newCandidateID)      
 --  BEGIN      
      
 --   INSERT INTO CandidatePreferredCommunication (CandidateID, IsEmail, IsPhone, IsOther, OtherText,      
 --   AlternativeContactInfo, IsSMS)      
 --    VALUES (@newCandidateID, @CPC_IsEmail, @CPC_IsPhone, @CPC_IsOther, @CPC_OtherText, @CPC_AlternativeContactInfo, @CPC_IsSMS);      
 --  END;      
 --  ELSE      
 --  IF EXISTS (SELECT TOP 1      
 --     CandidateID      
 --    FROM CandidateMaster WITH (NOLOCK)      
 --    WHERE CandidateID = @newCandidateID)      
 --  BEGIN      
      
 --   UPDATE CandidatePreferredCommunication      
 --   SET IsEmail = @CPC_IsEmail      
 --      ,IsPhone = @CPC_IsPhone      
 --      ,IsOther = @CPC_IsOther      
 --      ,OtherText = @CPC_OtherText      
 --      ,AlternativeContactInfo = @CPC_AlternativeContactInfo      
 --      ,IsSMS = @CPC_IsSMS      
 --   --   ,LinkID = @CPI_LinkID      
 --   WHERE CandidateID = @newCandidateID;      
 --  END;      
 -- END;      
      
 -- -- ================================================================================      
 -- -- Candidate Alternate Point Of Contact      
 -- -- ================================================================================      
 -- IF (@newCandidateID IS NOT NULL)      
 -- BEGIN      
 --  IF NOT EXISTS (SELECT TOP 1 CandidateID      
 --    FROM CandidateAlternatePointOfContact WITH (NOLOCK)      
 --    WHERE CandidateID = @newCandidateID)      
 --  BEGIN      
      
 --   INSERT INTO CandidateAlternatePointOfContact (CompanyID,CandidateID, ContactName, ContactNumber, RelationshipOfContact)      
 --    VALUES (@CompanyID,@newCandidateID, @CAPC_ContactName, @CAPC_ContactNumber, @CAPC_RelationshipOfContact);      
 --  END;      
 --  ELSE      
 --  IF EXISTS (SELECT TOP 1      
 --     CandidateID      
 --    FROM CandidateMaster WITH (NOLOCK)      
 --    WHERE CandidateID = @newCandidateID)      
 --  BEGIN      
      
 --   UPDATE CandidateAlternatePointOfContact      
 --   SET ContactName = @CAPC_ContactName      
 --      ,ContactNumber = @CAPC_ContactNumber      
 --      ,RelationshipOfContact = @CAPC_RelationshipOfContact      
 --   --   ,LinkID = @CPI_LinkID      
 --   WHERE CandidateID = @newCandidateID;      
 --  END;      
 -- END;      
      
      
 -- -- ================================================================================      
 -- -- Candidate Voluntary Disclosure Transaction      
 -- -- ================================================================================      
 -- IF (@newCandidateID IS NOT NULL)      
 -- BEGIN      
 --  IF NOT EXISTS (SELECT TOP 1      
 --     CandidateID      
 --    FROM CandidateVoluntaryDisclosureTxn WITH (NOLOCK)      
 --    WHERE CandidateID = @newCandidateID)      
 --  BEGIN      
      
 --   INSERT INTO CandidateVoluntaryDisclosureTxn (CompanyID, CandidateID, DisabilityID, SupportContactName, SupportContactPhone      
 --   , Relationship, SupportContactEmail, IsAuthorizeToDiscuss, VeteranDisclosureID)      
 --    VALUES (@CompanyID, @newCandidateID, @CVDT_DisabilityID, @CVDT_SupportContactName, @CVDT_SupportContactPhone, @CVDT_Relationship, @CVDT_SupportContactEmail, @CVDT_IsAuthorizeToDiscuss, @CVDT_VeteranDisclosureID);      
 --  END;      
 --  ELSE      
 --  IF EXISTS (SELECT TOP 1      
 --     CandidateID      
 --    FROM CandidateMaster WITH (NOLOCK)      
 --    WHERE CandidateID = @newCandidateID)      
 --  BEGIN      
      
 --   UPDATE CandidateVoluntaryDisclosureTxn      
 --   SET DisabilityID = @CVDT_DisabilityID      
 --      ,SupportContactName = @CVDT_SupportContactName      
 --      ,SupportContactPhone = @CVDT_SupportContactPhone      
 --      ,Relationship = @CVDT_Relationship      
 --      ,SupportContactEmail = @CVDT_SupportContactEmail      
 --      ,IsAuthorizeToDiscuss = @CVDT_IsAuthorizeToDiscuss      
 --      ,VeteranDisclosureID = @CVDT_VeteranDisclosureID      
 --      --,LinkID = @CVDT_LinkID      
 --   WHERE CandidateID = @newCandidateID;      
 --  END;      
      
 --  IF (@CVDT_DisabilityID = 1)      
 --  BEGIN      
 --   Update CandidateMaster SET IsRAR = 1 WHERE CandidateID = @newCandidateID;      
 --  END;      
 -- END;      
      
      
 -- -- ================================================================================      
 -- -- Candidate Job Search Priority      
 -- -- ================================================================================      
 -- IF (@newCandidateID IS NOT NULL)      
 -- BEGIN      
 --  IF NOT EXISTS (SELECT TOP 1 CandidateID      
 --    FROM CandidateJobSearchPriority WITH (NOLOCK)      
 --    WHERE CandidateID = @newCandidateID)      
 --  BEGIN      
      
 --   INSERT INTO CandidateJobSearchPriority (CompanyID, CandidateID, JobSearchPriorityID)      
 --    VALUES (@CompanyID,  @newCandidateID, @CJSP_JobSearchPriorityID);      
 --  END;      
 --  ELSE      
 --  IF EXISTS (SELECT TOP 1      
 --     CandidateID      
 --    FROM CandidateMaster WITH (NOLOCK)      
 --    WHERE CandidateID = @newCandidateID)      
 --  BEGIN      
      
 --   UPDATE CandidateJobSearchPriority      
 --   SET JobSearchPriorityID = @CJSP_JobSearchPriorityID      
 --  --    ,LinkID = @CJSP_LinkID      
 --   WHERE CandidateID = @newCandidateID;      
 --  END;      
 -- END;      
      
 -- -- ================================================================================      
 -- -- Candidate Travel      
 -- -- ================================================================================      
 -- IF (@newCandidateID IS NOT NULL)      
 -- BEGIN      
 --  IF NOT EXISTS (SELECT TOP 1      
 --     CandidateID      
 --    FROM CandidateTravel WITH (NOLOCK)      
 --    WHERE CandidateID = @newCandidateID)      
 --  BEGIN      
      
 --   INSERT INTO CandidateTravel (CompanyID, CandidateID, TravelID, IsRelyOnPublicTransportation)      
 --    VALUES (@CompanyID, @newCandidateID, @CT_TravelID, @CT_IsRelyOnPublicTransportation);      
 --  END;      
 --  ELSE      
 --  IF EXISTS (SELECT TOP 1      
 --     CandidateID      
 --    FROM CandidateMaster WITH (NOLOCK)      
 --    WHERE CandidateID = @newCandidateID)      
 --  BEGIN      
      
 --   UPDATE CandidateTravel      
 --   SET TravelID = @CT_TravelID      
 --      ,IsRelyOnPublicTransportation = @CT_IsRelyOnPublicTransportation      
 ----      ,LinkID = @CT_LinkID      
 --   WHERE CandidateID = @newCandidateID;      
 --  END;      
 -- END;      
      
  SELECT      
   @newCandidateID;      
 END TRY      
 BEGIN CATCH      
  IF @@trancount > 0      
   ROLLBACK TRANSACTION;      
  EXEC uspErrorHandling;      
 END CATCH;      
 SET NOCOUNT OFF;      
END

GO

