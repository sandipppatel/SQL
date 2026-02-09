CREATE PROCEDURE[dbo].[Usp_SC_IU_CandidateMaster]    
-- =============================================    
-- Author  : Nikita    
-- Create date : 28-10-2015     
-- Update date : 26-11-2015    
-- Description : Insert/update Candidate master    
/*-----------------------------------------------------    
History    
-------     
Author   Date   Description    
-----------------------------------------------------    
Suchit Khunt 10-06-2022  Country Id Added    
Suchit Khunt 27-02-2022  Security enhancement    
*/     
-- =============================================    
-- Add the parameters for the stored procedure here      
@CandidateID         INT           = 0,    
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
@CompanyID           INT           = 0, --Added by Drashti on 29th May 2017    
@JobCoach            INT           = 0,    
@EmployeeSID         VARCHAR(100)  = NULL, --Added by Vaibhavi on 13 Jan 2021 for timesheet : requested by gerald    
@WorkExperienceTypeId INT = 0,      
--Start: Added by Suchit - AS it is used in Client Portal. Do not comment it.    
@ReferralFullName nvarchar(128) = NULL,    
@ReferralEmail nvarchar(128) = NULL,    
@TenantMasterId INT = NULL,    
@CandidateSourceMasterID INT = NULL,    
@ClientID INT = NULL,    
@CandidateSourceTxnID INT = NULL,    
@OtherClientJobRestrictTime DATETIME = NULL,      
@CountryID INT = 0,    
@PasswordHashEncoded   nvarchar(2048) = NULL,    
@Salt VARBINARY(32) = NULL,      
@ID                  INT OUTPUT    
AS    
     BEGIN    
         BEGIN TRY    
             ---SET NOCOUNT ON added to prevent extra result sets from    
             SET NOCOUNT ON;    
             --check if candidate with same email or mobile or phone exist.    
    
             --SELECT @CandidateID = CandidateID    
             --FROM CandidateMaster cand WITH (NOLOCK)    
             --WHERE(Email = CASE    
             --                  WHEN @Email <> ''    
             --                       AND @Email IS NOT NULL    
             --                  THEN @Email    
             --              END    
             --     OR Mobile = CASE     
             --      WHEN @Mobile <> ''    
             --       AND @Mobile IS NOT NULL    
             --       THEN @Mobile    
             --      END    
             --     OR Mobile = CASE     
             --      WHEN @Home <> ''    
             --       AND @Home IS NOT NULL    
             --       THEN @Home    
             --      END    
             --     OR Home = CASE     
             --      WHEN @Home <> ''    
             --       AND @Home IS NOT NULL    
             --       THEN @Home    
             --      END    
             --     OR Home = CASE     
             --      WHEN @Mobile <> ''    
             --       AND @Mobile IS NOT NULL    
             --       THEN @Mobile    
             --      END    
             --     )    
             --     AND CandidateID <> @CandidateID;    
    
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
             DECLARE @IsSACompany BIT= 0;    
             IF EXISTS    
             (    
                 SELECT 1    
                 FROM UserMaster WITH (NOLOCK)    
                 WHERE UserID = @CreatedOrModifiedBy    
                       AND CompanyID = 1    
             )    
                 BEGIN    
                     SET @IsSACompany = 1;    
                 END;    
             ELSE    
                 BEGIN    
                     SET @IsSACompany = 0;    
                 END;    
    
   IF @CountryID =0 OR @CountryID IS NULL    
                BEGIN    
                    SET @CountryID = 1;    
             END;    
    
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
                      @CompanyID, --Added by Drashti on 29th May 2017    
                      @JobCoach, -- Added by Vaibhavi on 26th Jan 2020 for assigning job coach to candidate when created    
                      @EmployeeSID, --Added by Vaibhavi on 13 Jan 2021 for timesheet : requested by gerald    
       @WorkExperienceTypeId,          
       @TenantMasterId,    
       @CandidateSourceMasterID,    
       @ClientID,    
       @CandidateSourceTxnID,    
       @OtherClientJobRestrictTime,    
       @CountryID,    
       @PasswordHashEncoded,    
       @Salt    
                     );    
                     SET @ID = IDENT_CURRENT('CandidateMaster');    
     
      --IU Referral INFO    
      IF(@ReferralEmail != '' AND @ReferralEmail IS NOT NULL    
       AND @ReferralFullName != '' AND @ReferralFullName IS NOT NULL)    
      BEGIN    
        EXEC dbo.Usp_SC_IU_CandidateReferral    
       @CandidateID = @ID,    
       @ReferredName = @ReferralFullName,    
       @ReferredEmail = @ReferralEmail,    
       @ClientID = @ClientID;    
      END;    
                 END;    
             ELSE    
                 BEGIN ----------- Update record    
                     UPDATE [dbo].[CandidateMaster]    
                       SET    
                           Prefix = RTRIM(LTRIM(@Prefix)),    
                           FirstName = RTRIM(LTRIM(@FirstName)),    
                           MiddleName = RTRIM(LTRIM(@MiddleName)),    
                           LastName = RTRIM(LTRIM(@LastName)),    
                           SSN = RTRIM(LTRIM(@SSN)),    
                           Birthdate = @Birthdate,    
                           Email = RTRIM(LTRIM(LOWER(@Email))),    
                           VerifiedByEmail = @VerifiedByEmail,    
                           ProfileUpdatedOn = GETDATE(), --@ProfileUpdatedOn--commented by Nehal T - 04/04/2017    
                           Home = REPLACE(@Home, '-', ''),    
                           Mobile = REPLACE(@Mobile, '-', ''),    
                           WORK = REPLACE(@Work, '-', ''),    
                           WorkExt = @Extension,    
                           Fax = @Fax,    
                           ModifiedBy = @CreatedOrModifiedBy,    
                           ModifiedDate = GETDATE(),    
                           IsRAR = @IsRAR,    
                           CompanyID = @CompanyID,    
                           AssignedJobCoach = @JobCoach, -- Added by Vaibhavi on 26th Jan 2020 for assigning job coach to candidate when created    
                           EmployeeSID = @EmployeeSID, --Added by Vaibhavi on 13 Jan 2021 for timesheet : requested by gerald    
         WorkExperienceTypeId = @WorkExperienceTypeId ,    
         CandidateSourceMasterID=  @CandidateSourceMasterID,    
         ClientID= @ClientID,    
         CandidateSourceTxnID = @CandidateSourceTxnID,    
         OtherClientJobRestrictTime= @OtherClientJobRestrictTime,    
         CountryID=@CountryID    
                     WHERE CandidateID = @CandidateID;    
                     IF @PasswordHashEncoded IS NOT NULL    
                        AND @Salt IS NOT NULL    
                         BEGIN    
                             UPDATE [dbo].[CandidateMaster]    
                               SET PasswordHashEncoded = @PasswordHashEncoded, Salt = @Salt     
                             WHERE CandidateID = @CandidateID;    
                         END;    
                     SET @ID = @CandidateID;    
                 END;    
    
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
             ) = ''    
                 BEGIN    
                     UPDATE [dbo].[CandidateMaster]    
                       SET    
                           CandidateCode = @Code    
                     WHERE CandidateID = @ID;    
                 END;    
             IF @JobCoach > 0    
                AND NOT EXISTS    
             (    
                 SELECT 1    
                 FROM CandidateAssignTxn WITH (NOLOCK)    
                 WHERE CandidateID = @ID    
                       AND UserID = @JobCoach    
             )    
                AND @IsSACompany = 1    
                 BEGIN    
                     INSERT INTO CandidateAssignTxn    
                     (CandidateID,    
                      UserID,    
                      CandidateAssignDate,    
                      IsCandidateAssignActive,    
                      CreatedBy,    
                      CreatedDate,    
                      CompanyID    
                     )    
                     VALUES    
                     (@ID,    
                      @JobCoach,    
                      GETDATE(),    
                      1,    
                      @CreatedOrModifiedBy,    
                      GETDATE(),    
                     (    
                         SELECT CompanyID    
                         FROM CandidateMaster WITH (NOLOCK)    
                         WHERE CandidateID = @ID    
                     )    
                     );    
                 END;    
             SELECT @ID;    
         END TRY    
         BEGIN CATCH    
             EXEC dbo.uspErrorHandling;    
         END CATCH;    
     END;

GO

