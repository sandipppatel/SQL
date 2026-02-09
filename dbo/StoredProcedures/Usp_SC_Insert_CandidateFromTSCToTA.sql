
CREATE PROCEDURE[Usp_SC_Insert_CandidateFromTSCToTA]        
/*          
-- =============================================          
-- Author:  Ravisha         
-- Create date: 18 Dec 2024          
-- Description: Move candidate from TSC to SA Web API          
*/          
-- =============================================         
-- Add the parameters for the stored procedure here          
@CandidateID         INT           = 0,        
@WorkSpaceID  INT    =0,      
@Prefix              VARCHAR(10)   = NULL,        
@FirstName           VARCHAR(50)   = NULL,        
@MiddleName          VARCHAR(30)   = NULL,        
@LastName            VARCHAR(50)   = NULL,        
@SSN                 VARCHAR(250)  = NULL,        
@Birthdate           DATETIME      = NULL,        
@Email               VARCHAR(255)  = NULL,        
@Relocation          BIT           = 0,        
@VerifiedByEmail     BIT           = 0,        
@AdditionalInfo      VARCHAR(MAX)  = NULL,        
@ProfileUpdatedOn    DATETIME      = NULL,         
@Home                VARCHAR(15)   = NULL,        
@Mobile              VARCHAR(15)   = NULL,        
@Work                VARCHAR(15)   = NULL,        
@Extension           VARCHAR(10)   = NULL,        
@Fax                 VARCHAR(15)   = NULL,        
@OtherPhone          VARCHAR(15)   = NULL,        
@CreatedOrModifiedBy INT           = 0,        
@IsRAR               BIT           = 0,        
@CompanyID           INT           = 0,       
@JobCoach            INT           = 0,        
@EmployeeSID         VARCHAR(100)  = NULL,      
@WorkExperienceTypeId INT = 0,         
@ReferralFullName nvarchar(128) = NULL,        
@ReferralEmail nvarchar(128) = NULL,        
@TenantMasterId INT = NULL,        
@CandidateSourceMasterID INT = NULL,        
@ClientID INT = NULL,        
@CandidateSourceTxnID INT = NULL,        
@OtherClientJobRestrictTime DATETIME = NULL,        
@CountryID INT = 0,      
@Address1 VARCHAR(100)= NULL,       
@Address2 VARCHAR(100)= NULL,      
@ZIPCode VARCHAR(12)= NULL,      
@ZipCodeID INT = 0,      
@PortalNameID INT = NULL,       
@ResumeLabel VARCHAR(100) = NULL,       
@ResumeContent VARCHAR(MAX) = NULL,      
@PasswordHashEncoded VARCHAR(MAX) = NULL,        
@Salt VARCHAR(MAX) = NULL        
AS        
     BEGIN        
         BEGIN TRY        
             ---SET NOCOUNT ON added to prevent extra result sets from        
             SET NOCOUNT ON;        
                  
     DECLARE @SourceComment VARCHAR(100)  , @ID INT        
   SET @SOurceComment ='Usp_SC_Insert_CandidateFromTSCToTA'          
      
             DECLARE @FL CHAR(1), @LL CHAR(1), @Code VARCHAR(100);        
             DECLARE @L INT= 0;        
             IF @FirstName IS NOT NULL        
                AND @FirstName <> ''        
                 BEGIN        
                     SET @FL = UPPER(        
                                    (        
                                        SELECT SUBSTRING(RTRIM(LTRIM(@FirstName)), 0, 2)        
                                    ));        
                 END;        
            IF @LastName IS NOT NULL        
                AND @LastName <> ''        
                 BEGIN        
                     SET @LL = UPPER(        
                                    (        
                                        SELECT SUBSTRING(RTRIM(LTRIM(@LastName)), 0, 2)        
                                    ));        
                 END;        
             DECLARE @IsSACompany BIT= (SELECT keyvalue FROM Appconfig WITH(NOLOCK) WHERE keytext = 'RCI.Company.SourceAbled');        
                  
        
   IF @CountryID =0 OR @CountryID IS NULL        
                BEGIN        
                    SET @CountryID = 1;        
             END;        
    SET @PortalNameID =      
                         (      
                             SELECT PortalNameID      
                             FROM PortalNameMaster WITH (NOLOCK)      
                             WHERE PortalNameText = 'The Spectrum Careers'                               );      
             IF(@CandidateID = 0        
                OR @CandidateID IS NULL)        
               AND NOT EXISTS        
             (        
             SELECT 1        
                 FROM CandidateMaster WITH (NOLOCK)        
                 WHERE Email = @Email        
             )        
                 BEGIN ----------  Insert record        
                     INSERT INTO [dbo].[CandidateMaster]        
      (Prefix,        
      FirstName,        
      MiddleName,        
      LastName,        
      SSN,        
      Birthdate,        
      Email,        
      Relocation,        
      VerifiedByEmail,        
      AdditionalInfo,        
      ProfileUpdatedOn,        
      Password,        
      Fax,        
      Mobile,        
      Home,        
      WORK,        
      WorkExt,        
      CreatedBy,        
      CreatedDate,        
      ModifiedBy,        
      ModifiedDate,        
      IsRAR,        
      CompanyID, --Added by Drashti on 29th May 2017        
      AssignedJobCoach, -- Added by Vaibhavi on 26th Jan 2020 for assigning job coach to candidate when created        
      EmployeeSID, --Added by Vaibhavi on 13 Jan 2021 for timesheet : requested by gerald,        
      WorkExperienceTypeId,            
      TenantMasterId,        
      CandidateSourceMasterID,        
      ClientID,         
      CandidateSourceTxnID,        
      OtherClientJobRestrictTime,        
      CountryID,        
      PasswordHashEncoded,         
      Salt        
                     )        
                     VALUES        
                     (@Prefix,        
                      RTRIM(LTRIM(@FirstName)),        
                      RTRIM(LTRIM(@MiddleName)),        
                      RTRIM(LTRIM(@LastName)),        
                      RTRIM(LTRIM(@SSN)),        
                      @Birthdate,        
                      RTRIM(LTRIM(LOWER(@Email))),        
                      @Relocation,        
                      @VerifiedByEmail,        
                      @AdditionalInfo,        
                      GETDATE(), --@ProfileUpdatedOn--commented by Nehal T - 04/04/2017        
                      ' ',        
                      @Fax,        
                      REPLACE(@Mobile, '-', ''),        
                      REPLACE(@Home, '-', ''),        
                      REPLACE(@Work, '-', ''),        
                      @Extension,        
                      @CreatedOrModifiedBy,        
                      GETDATE(),        
                      @CreatedOrModifiedBy,        
                      GETDATE(),        
                      @IsRAR,        
                      @IsSACompany,      
                      @JobCoach,       
                      @EmployeeSID,         
     @WorkExperienceTypeId,              
     @TenantMasterId,        
     @CandidateSourceMasterID,        
     @ClientID,        
     @CandidateSourceTxnID,        
     @OtherClientJobRestrictTime,        
     @CountryID,        
     CONVERT(VARBINARY(MAX), @PasswordHashEncoded),        
     CONVERT(VARBINARY(MAX), @Salt)             
                     );        
                     SET @ID = IDENT_CURRENT('CandidateMaster');        
         
             SET @L = CASE        
                          WHEN @ID <> 0        
                          THEN        
             (        
                 SELECT LEN(@ID)        
             )        
                          ELSE 0        
                      END;        
             IF @ID <> 0        
                 BEGIN        
                     SET @Code =        
                     (        
                         SELECT(@FL + SUBSTRING(CONVERT( VARCHAR(255), NEWID()), 0, (8-@L)) + @LL) + CAST(@ID AS VARCHAR)        
                     );        
                 END;        
             ELSE        
                 BEGIN        
                     SET @Code =        
                     (        
                         SELECT(@FL + SUBSTRING(CONVERT( VARCHAR(255), NEWID()), 0, (8-@L)) + @LL) + CAST(@ID AS VARCHAR)        
                     );        
                 END;        
             IF EXISTS        
             (        
                 SELECT 1        
                 FROM CandidateMaster WITH (NOLOCK)        
                 WHERE CandidateCode = @Code        
             )        
                 BEGIN        
SET @Code =        
                     (        
           SELECT(@FL + SUBSTRING(CONVERT( VARCHAR(255), NEWID()), 0, (8-@L)) + @LL) + CAST(@ID AS VARCHAR)        
                     );        
                 END;        
             IF        
             (        
                 SELECT CandidateCode        
                 FROM CandidateMaster WITH (NOLOCK)        
                 WHERE CandidateID = @ID        
             ) IS NULL        
             OR        
             (        
                 SELECT CandidateCode        
                 FROM CandidateMaster WITH (NOLOCK)        
                 WHERE CandidateID = @ID        
             ) = ''                     BEGIN        
                     UPDATE [dbo].[CandidateMaster]        
                       SET        
                           CandidateCode = @Code        
                     WHERE CandidateID = @ID;        
                 END;        
      DECLARE @ID1 INT = 0, @CAD INT = 0;        
   IF EXISTS(SELECT 1 FROM CandidateContactTxn WITH(NOLOCK) WHERE CandidateID = @ID)          
       BEGIN          
       SELECT @CAD =  (SELECT TOP 1 AddressID FROM CandidateContactTxn WITH(NOLOCK) WHERE CandidateID = @ID)          
       END          
         EXEC dbo.usp_SC_IU_AddressMaster          
                          @Address1 = @Address1,          
                          @Address2 = @Address2,          
                         -- @ZIPCode = @ZIPCode,          
        @ZIPCodeID = @ZipCodeID,          
                          @AddressID = @CAD,          
        @CompanyID = @IsSACompany,          
        --@CountryID = 0,          
        --@CityID = 0,          
                          @ID = @ID1 OUTPUT;          
         IF @ID1 IS NOT NULL AND @ID1 <> 0          
         BEGIn          
        SET @CAD = @ID1          
         END          
                         IF NOT EXISTS          
                           (          
                               SELECT 1          
                               FROM CandidateContactTxn WITH (NOLOCK)          
                               WHERE CandidateID = @ID          
                           )          
                             BEGIN          
                                 INSERT INTO [CandidateContactTxn]          
                                 ([AddressID],          
                                  [CandidateID]          
                                 )          
                                 VALUES          
                                 (@CAD,          
                                  @ID          
                                 );          
                             END;          
                         ELSE                                   
                             BEGIN          
                                 UPDATE CandidateContactTxn          
                                   SET          
                                       AddressID = @CAD          
                                 WHERE CandidateID = @ID;          
                             END;          
   --ADD/UPDATE/DEL CANDIDATEPORTAL          
                         IF NOT EXISTS          
                         (          
                             SELECT 1          
                             FROM CandidatePortal WITH (NOLOCK)          
                             WHERE CandidateID = @ID          
                         )          
                             BEGIN          
                                 IF(@PortalNameID <> 0          
                                    AND @PortalNameID IS NOT NULL          
                                      
                                 )          
                                 --INSERT          
                                     BEGIN          
                                         INSERT INTO [CandidatePortal]          
                                         (PortalNameID,       
                                          CANDIDATEID,          
                                          CreatedBy,          
                    WorkSpaceID -- Added by vaibhavi on 6th jan - add source as TSC for candidate pulled from TSC          
                                         )          
                                         VALUES          
                                         (@PortalNameID,       
                                          @ID,          
                                          @CreatedOrModifiedBy,          
                                          @WorkSpaceID -- Added by vaibhavi on 6th jan - add source as TSC for candidate pulled from TSC          
                                         );          
            END;          
                             END;          
                         IF NOT EXISTS          
                         (          
                             SELECT 1          
                             FROM TSCProfile WITH (NOLOCK)          
                             WHERE CandidateID =          
                             (          
                                 SELECT CandidateID          
                                 FROM CandidateMaster WITH (NOLOCK)          
                                 WHERE Email = @Email          
                             )          
                         )          
                             BEGIN          
        DECLARE @TSCUrl VARCHAR(1000) = NULL          
             
        SELECT @TSCUrl = (SELECT UrlName FROM WebSiteURL WITH(NOLOCK) WHERE URLID = 9) + 'jobseeker/ViewResume?WorkSpaceId='+dbo.AESEncrypt(CAST(@WorkSpaceID AS varchar))          
                                 INSERT INTO TSCProfile(TSCProfileUrl,CandidateID)          
                                 VALUES          
                                 ( @TSCUrl,          
                                 (          
                                     SELECT CandidateID          
                                     FROM CandidateMaster WITH (NOLOCK)          
                       WHERE Email = @Email          
                                 )          
                                 );          
                             END;          
                     END;       
      --add/update CandidateResume               
                     IF NOT EXISTS          
                     (          
                         SELECT 1          
                         FROM CandidateResume WITH (NOLOCK)          
                         WHERE CandidateID = @ID          
                     )  AND @ResumeContent IS NOT NULL AND @ResumeContent <> ''          
                         BEGIN          
                             --insert          
                             INSERT INTO CandidateResume          
                             (ResumeLabel,          
                              ResumeContent,          
                              CreatedDate,          
                              CandidateID          
                             )          
                             VALUES          
                             (RTRIM(LTRIM(@ResumeLabel)),   
        CONVERT(VARBINARY(MAX), @ResumeContent),          
                              GETDATE(),          
                              @ID          
                             );          
                         END;         
           
        DECLARE @FileExt VARCHAR(100) = NULL, @FileType VARCHAR(1000) = NULL          
        IF @ResumeLabel IS NOT NULL AND @ResumeLabel <> ''          
        BEGIN          
       SELECT @FileExt = reverse(left(reverse(RTRIM(LTRIM(@ResumeLabel))),charindex('.',reverse(RTRIM(LTRIM(@ResumeLabel))))-1))          
        END          
        IF @FileExt IS NOT NULL AND @FileExt <> ''          
        BEGIN          
         SELECT @FileType = CASE WHEN           
         LOWER(@FileExt) = 'pdf'          
        THEN 'application/pdf'          
         WHEN LOWER(@FileExt) = 'doc'          
        THEN 'application/msword'          
         WHEN LOWER(@FileExt) = 'docx'          
        THEN 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'          
         WHEN LOWER(@FileExt) = 'txt'          
        THEN 'text/plain'          
         END          
        END          
       --- Submission Resume          
       IF NOT EXISTS          
                     (          
                         SELECT 1          
                         FROM SubmissionResume WITH (NOLOCK)          
                         WHERE CandidateID = @ID          
                     )  AND @ResumeContent IS NOT NULL AND @ResumeContent <> ''          
                         BEGIN          
                             --insert                 
                             INSERT INTO SubmissionResume          
                             (          
                              CandidateID          
         ,[FileName]          
         ,[FileExtension]          
         ,[FileType]          
         ,[FileContent]          
         ,[CreatedBy]          
         ,[CreatedDate]          
         ,[CompanyID]          
         ,[IsActive]          
                             )          
                             VALUES          
                             (          
        @ID,          
        RTRIM(LTRIM(@ResumeLabel)),          
        '.' + @FileExt,          
        @FileType,      
  CONVERT(VARBINARY(MAX), @ResumeContent),          
        @CreatedOrModifiedBy,          
        GETDATE(),          
        1,          
        1          
                             );          
                         END;          
             
          EXEC dbo.[Usp_SC_IU_CandidateInfoTraceTxn] @Candidateid=@ID,@SourceComment=@SourceComment,@Userid=@CreatedOrModifiedBy         
                  
   SELECT @ID;        
         END TRY        
         BEGIN CATCH        
             EXEC dbo.uspErrorHandling;        
         END CATCH;        
     END;

GO

