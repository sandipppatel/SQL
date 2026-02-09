
CREATE PROCEDURE[dbo].[Usp_SC_IU_JobSeeker_ClientPortal]      
-- =============================================        
-- Author:  Suchit Khunt        
-- Create date: 27-02-2023        
-- Description: Candidate Registration        
----------------------------------------------------------------------------------------------------------------------        
-- Change History        
----------------------------------------------------------------------------------------------------------------------        
--Sr.No  Updated date  Updated By  Description        
-- 1.  20/07/2023   Kunal   Add code to Insert data into SourcePros and SourceProsIndia DB Also        
-- 2.  2023-08-07   Suchit   Candidate Code Feature Added        
-- 3.  2023-11-01   Suchit   Resume Content Addded        
-- 3.  2023-11-01   Suchit   Address 1, 2 added        
-- 4.  2025-05-02   VT     To add Portalid in the candidate Details      
-- =============================================        
@FirstName VARCHAR(100) = '',      
@MiddleName VARCHAR(100) = '',      
@LastName VARCHAR(100) = '',      
@Email VARCHAR(100) = '',      
@Address1 VARCHAR(100) = '',      
@Address2 VARCHAR(100) = '',      
@ContactNumber VARCHAR(100) = '',      
@Zipcode NVARCHAR(10) = '',      
@IsSubscribed BIT = 0,      
@IsTermsAndCondAgreed BIT = 0,      
@ResumeID INT = 0,      
@ResumeLable VARCHAR(100) = NULL,      
@ResumeContentType VARCHAR(100) = NULL,      
@ResumeContent VARCHAR(MAX) = NULL,      
@ResumeContentBinary VARBINARY(MAX) = NULL,      
@ResumeExtension VARCHAR(10) = NULL,      
@CompanyID INT = 14,      
@WorkExperienceTypeId INT = 0,      
@ReferralFullName NVARCHAR(128) = NULL,      
@ReferralEmail NVARCHAR(128) = NULL,      
@TenantMasterId INT = NULL,      
@CandidateSourceMasterID INT = 2,      
@ClientID INT = NULL,      
@CandidateSourceTxnID INT = NULL,      
@OtherClientJobRestrictTime DATETIME = NULL,      
@CandidateID INT = 0,      
@CountryID INT = 1,      
@PasswordHashEncoded NVARCHAR(4000) = NULL,      
@Salt VARBINARY(32) = NULL,      
@IsMemberOfMedicalProgram BIT = NULL,      
@CityID INT = NULL,      
@ZIPCodeID INT = 0,      
@ContactTalent INT = 1--Email preference communication      
AS      
BEGIN      
 SET NOCOUNT ON;      
 BEGIN TRY      
  DECLARE @ID AS INT = 0;      
     
  DECLARE @AddressID AS INT = 0;      
     
     
  -- Fetch current AddressID        
  SET @AddressID = ISNULL((SELECT TOP 1      
    AddressID      
   FROM CandidateContactTxn WITH (NOLOCK)      
   WHERE CandidateID = @CandidateID)      
  , 0);      
  
  IF @CompanyID IS NULL OR @CompanyID = 0  
  BEGIN  
      SET @CompanyID = 14;  
  END  
     
  -- Add/Update data into CandidateMaster        
  IF (@CandidateID = 0)      
  BEGIN      
     
   INSERT INTO [dbo].[CandidateMaster] (FirstName,      
   MiddleName,      
   LastName,      
   Email,      
   CreatedBy,      
   CreatedDate,      
   IsRAR,      
   CompanyID,      
   WorkExperienceTypeId,      
   TenantMasterId,      
   CandidateSourceMasterID,      
   ClientID,      
   CandidateSourceTxnID,      
   OtherClientJobRestrictTime,      
   CountryID,      
   CityID,      
   Mobile,      
   PasswordHashEncoded,      
   Salt,      
   IsMemberOfMedicalProgram,      
   ProfileUpdatedOn,      
   LinkID)      
    VALUES (RTRIM(LTRIM(@FirstName)), RTRIM(LTRIM(@MiddleName)), RTRIM(LTRIM(@LastName)), RTRIM(LTRIM(LOWER(@Email))), 55,--created by defaut Auto Generate  
 GETDATE(), 0, @CompanyID, @WorkExperienceTypeId, @TenantMasterId, @CandidateSourceMasterID, @ClientID, @CandidateSourceTxnID, @OtherClientJobRestrictTime, @CountryID, @CityID, @ContactNumber, @PasswordHashEncoded, @Salt, @IsMemberOfMedicalProgram, GETDATE(), NEWID());      
     
   SET @CandidateID = IDENT_CURRENT('CandidateMaster');      
     
   IF (@CandidateID > 0)      
   BEGIN      
     
    IF NOT EXISTS (SELECT      
       1      
      FROM CandidatePreferredCommunicationTxn WITH (NOLOCK)      
      WHERE candidateID = @CandidateID      
      AND PreferredCommunicationID = 3--PreferredCommunicationmaster-Marketing Messages      
     )      
    BEGIN      
     DECLARE @IsEmail BIT = 0      
         ,@IsSMS BIT = 0      
     IF (@ContactTalent = 1)--EMAIL      
      SET @IsEmail = 1      
     IF (@ContactTalent = 2)--SMS      
      SET @IsSMS = 1      
     IF (@ContactTalent = 3)      
     BEGIN      
      SET @IsEmail = 1      
      SET @IsSMS = 1      
     END      
     INSERT INTO CandidatePreferredCommunicationTxn (CandidateID      
     , PreferredCommunicationID      
     , IsEmail      
     , IsSMS      
     , IsBrowser      
     , CompanyID      
     , LinkID)      
      VALUES (@CandidateID, 3, @IsEmail, @IsSMS, 0, 1, NEWID())      
    END      

	IF NOT EXISTS(SELECT  
       1  
      FROM CandidatePortal WITH (NOLOCK)  
      WHERE candidateID = @CandidateID   
     )  
	 BEGIN
	    Insert into CandidatePortal 
		   (
		   PortalName,
		   CandidateID,
		   CreatedBy,
		   CreatedDate,
		   PortalNameID,
		   CompanyID)
		values(
			'Others',
			@CandidateID,
			55,
			GetDate(),
			10, 
			1)
	 END
   END      
   -- START: Candidate Code        
   DECLARE @FL CHAR(1)      
       ,@LL CHAR(1)      
       ,@Code VARCHAR(100);      
   DECLARE @L INT = 0;      
     
   IF @FirstName IS NOT NULL      
    AND @FirstName <> ''      
   BEGIN      
    SET @FL = UPPER((SELECT      
      SUBSTRING(RTRIM(LTRIM(@FirstName)), 0, 2))      
    );      
   END;      
   IF @LastName IS NOT NULL      
    AND @LastName <> ''      
   BEGIN      
    SET @LL = UPPER((SELECT      
      SUBSTRING(RTRIM(LTRIM(@LastName)), 0, 2))      
    );      
   END;      
     
   SET @L =      
   CASE      
    WHEN @CandidateID <> 0 THEN (SELECT      
       LEN(@CandidateID))      
    ELSE 0      
   END;      
     
   SET @Code = (SELECT      
     (@FL + SUBSTRING(CONVERT(VARCHAR(255), NEWID()), 0, (8 - @L)) + @LL) + CAST(@CandidateID AS VARCHAR));      
   IF EXISTS (SELECT      
      1      
     FROM CandidateMaster WITH (NOLOCK)      
     WHERE CandidateCode = @Code)      
   BEGIN      
    SET @Code = (SELECT      
      (@FL + SUBSTRING(CONVERT(VARCHAR(255), NEWID()), 0, (8 - @L)) + @LL) + CAST(@CandidateID AS VARCHAR));      
   END;      
   IF (SELECT      
      CandidateCode      
     FROM CandidateMaster WITH (NOLOCK)      
     WHERE CandidateID = @CandidateID)      
    IS NULL      
    OR (SELECT      
      CandidateCode      
     FROM CandidateMaster WITH (NOLOCK)      
     WHERE CandidateID = @CandidateID)      
    = ''      
   BEGIN      
    UPDATE [dbo].[CandidateMaster]      
    SET CandidateCode = @Code      
    WHERE CandidateID = @CandidateID;      
   END;      
  -- END: Candidate Code        
     
  END;      
  ELSE      
  BEGIN      
   -- todo : add remaining update params        
   UPDATE [dbo].[CandidateMaster]      
   SET FirstName = @FirstName      
      ,MiddleName = @MiddleName      
      ,LastName = @LastName      
      ,CountryID = @CountryID      
      ,Mobile = @ContactNumber      
      ,WorkExperienceTypeId = @WorkExperienceTypeId      
      ,ModifiedBy = @CandidateID      
      ,ModifiedDate = GETDATE()      
      ,CityID = @CityID      
   WHERE CandidateID = @CandidateID;      
     
     
   IF (@PasswordHashEncoded IS NOT NULL      
    AND @PasswordHashEncoded != '')      
   BEGIN      
    UPDATE [dbo].[CandidateMaster]      
    SET PasswordHashEncoded = @PasswordHashEncoded      
    WHERE CandidateID = @CandidateID;      
   END;      
  END;      
     
  IF (@Zipcode IS NOT NULL AND @Zipcode <> '')    
  BEGIN    
 SELECT @ZIPCodeID = ZipCodeID FROM ZIPCodeMaster WITH(NOLOCK) WHERE ZipCode = @Zipcode    
  END    
  -- Add/Update data into AddressMaster        
  IF (@ZIPCodeID IS NOT NULL      
   AND @ZIPCodeID > 0)      
  BEGIN      
   SET @ID = 0;      
   DECLARE @LinkId AS UNIQUEIDENTIFIER = NEWID();      
   EXEC dbo.Usp_SC_IU_AddressMaster @AddressID = @AddressID      
           ,@Address1 = @Address1      
           ,@Address2 = @Address2      
           ,@ZIPCodeID = @ZIPCodeID      
           ,@CompanyID = @CompanyID      
           ,@ID = @ID OUTPUT;      
     
   -- Add/Update data into CandidateContactTxn        
   IF (NOT EXISTS (SELECT      
      1      
     FROM CandidateContactTxn WITH (NOLOCK)      
     WHERE CandidateID = @CandidateID)      
    )      
   BEGIN      
     
    INSERT INTO [dbo].[CandidateContactTxn] ([AddressID],      
    [CandidateID], LinkID)      
     VALUES (@ID, @CandidateID, NEWID());      
   END;      
   ELSE      
   BEGIN      
     
    UPDATE dbo.CandidateContactTxn      
    SET AddressID = @ID      
    WHERE CandidateID = @CandidateID;      
   END;      
  END;      
     
     
  -- Add/Update data into CandidateFlag for the subscription        
  IF (@IsSubscribed = 0)      
  BEGIN      
   INSERT INTO CandidateFlag (CandidateID, FlagID, Comment, CompanyID, LinkID)      
    VALUES (@CandidateID, 12, 'Unsubscribed by user for email notifications', 1, NEWID());      
  END;      
  ELSE      
  BEGIN      
   DELETE FROM CandidateFlag      
   WHERE CandidateID = @CandidateID      
    AND FlagID = 12;      
  END;      
     
     
     
  -- Add/Update data into CandidateResume        
  IF (@ResumeLable IS NOT NULL      
   AND @ResumeContent IS NOT NULL)      
  BEGIN      
   IF (NOT EXISTS (SELECT      
      1      
     FROM CandidateResume WITH (NOLOCK)      
     WHERE CandidateID = @CandidateID)      
    )      
   BEGIN      
    INSERT INTO [dbo].CandidateResume (ResumeLabel,      
    ResumeContent,      
    CreatedDate,      
    CandidateID,      
    CompanyID, LinkID)      
     VALUES (@ResumeLable, @ResumeContent, GETDATE(), @CandidateID, @CompanyID, NEWID());      
     
    INSERT INTO [dbo].DisplayCandidateResume (CandidateID,      
    HTMLResumeContent,      
    CompanyID)      
     VALUES (@CandidateID, @ResumeContent, @CompanyID);      
   END;      
   ELSE      
   BEGIN      
    UPDATE CandidateResume      
    SET ResumeLabel = @ResumeLable      
       ,ResumeContent = @ResumeContent      
    WHERE CandidateID = @CandidateID;      
   END;      
     
     
   -- Add/Update data into SubmissionResume        
   INSERT INTO [dbo].SubmissionResume (CandidateID,      
   [FileName],      
   FileExtension,      
   FileType,      
   FileContent,      
   CreatedBy,      
   CreatedDate,      
   CompanyID, LinkID)      
    VALUES (@CandidateID, REPLACE(@ResumeLable, ',', ''), @ResumeExtension, @ResumeContentType, @ResumeContentBinary, @CandidateID, GETDATE(), @CompanyID, NEWID());      
  END;      
     
  -- Add/Update CandidateReferral        
  IF (@ReferralEmail != ''      
   AND @ReferralEmail IS NOT NULL      
   AND @ReferralFullName != ''      
   AND @ReferralFullName IS NOT NULL)      
  BEGIN      
   EXEC dbo.Usp_SC_IU_CandidateReferral @CandidateID = @CandidateID      
            ,@ReferredName = @ReferralFullName      
            ,@ReferredEmail = @ReferralEmail      
            ,@ClientID = @ClientID;      
  END;      
     
     
  SELECT    @CandidateID;      
     
 END TRY      
 BEGIN CATCH      
  EXEC uspErrorHandling;      
 END CATCH;      
 SET NOCOUNT OFF;      
END

GO

