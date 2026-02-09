CREATE PROCEDURE [Beta_Usp_Career_IU_CandidateMaster]
-- =============================================
-- Author		: Apeksha Patel
-- Create date	:  14-March-2019
-- Description	: Insert/update Candidate master

/*  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo.	UpdatedDate			UpdatedBy		Description  
1		07 - AUG - 2023		Shailesh Desai	Added condition For CountryID 0 SET 1. 
2		19 - JAN - 2024		Shailesh Desai	Only check in Table for Existing Candidate When @CandidateId is 0. 
  
*/  

/* Parameters	:
Declare ID int 
EXEC	 [dbo].[Beta_Usp_Career_IU_CandidateMaster]
		@CandidateID = 1,
		@Prefix = NULL,
		@FirstName = N'RANJANA',
		@MiddleName = NULL,
		@LastName = N'PAUL',
		@SSN = NULL,
		@Birthdate = NULL,
		@Email = N'ranjan3paul@yahoo.com',
		@Relocation = NULL,
		@VerifiedByEmail = NULL,
		@AdditionalInfo = N'Industry	CompanySize:	NoPreference',
		@ProfileUpdatedOn = NULL,
		@Password = N'VS3IP8UHpKJxz0Yw4fVfAw==',
		@Home = N'9999999999',
		@Mobile = N'9999999999',
		@Work = N'9999999999',
		@Extension = N'1234',
		@Fax = N'9999999999',
		@CreatedOrModifiedBy= 66,
		@ID = @ID OUTPUT
*/

-- =============================================
-- Add the parameters for the stored procedure here		
@CandidateID             INT            = 0,
@Prefix                  VARCHAR(10)    = NULL,
@FirstName               VARCHAR(50)    = NULL,
@MiddleName              VARCHAR(30)    = NULL,
@LastName                VARCHAR(50)    = NULL,
@SSN                     VARCHAR(250)   = NULL,
@Birthdate               DATETIME       = NULL,
@Email                   VARCHAR(255)   = NULL,
@Relocation              BIT            = 0,
@VerifiedByEmail         BIT            = 0,
@AdditionalInfo          VARCHAR(MAX)   = NULL,
@ProfileUpdatedOn        DATETIME       = NULL,
@Password                NVARCHAR(100)  = NULL,
@Home                    VARCHAR(15)    = NULL,
@Mobile                  VARCHAR(15)    = NULL,
@Work                    VARCHAR(15)    = NULL,
@Extension               VARCHAR(10)    = NULL,
@Fax                     VARCHAR(15)    = NULL,
@OtherPhone              VARCHAR(15)    = NULL,
@CreatedOrModifiedBy     INT            = 0,
@IsRAR                   BIT            = 0,
@CompanyID               TINYINT        = 1,
@ID                      INT OUTPUT,
@CandidateProfileImageID INT            = 0,
@FileName                VARCHAR(300)   = NULL,
@FileExtension           VARCHAR(10)    = NULL,
@FileType                VARCHAR(255)   = NULL,
@FileContent             VARBINARY(MAX) = NULL,
@CountryId				 INT			= 0,
@CityID					 INT			= 0,
@CandidateRegistrationSourceMasterId INT = 0,
@CandidateJobLocationID INT = 0,
@PasswordHashEncoded NVARCHAR(2048) = NULL,
@Salt	VARBINARY(32)	= NULL
AS
     BEGIN
         BEGIN TRY
             ---SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             --check if candidate with same email or mobile or phone exist.

			 IF(@CandidateID = 0)
			 BEGIN
				SELECT @CandidateID = CandidateID
             FROM CandidateMaster cand WITH (NOLOCK)
             WHERE(Email = CASE
                               WHEN @Email <> ''
                                    AND @Email IS NOT NULL
                               THEN @Email
                           END
                   OR Mobile = CASE
                                   WHEN @Mobile <> ''
                                        AND @Mobile IS NOT NULL
                                   THEN @Mobile
                               END
                   OR Mobile = CASE
                                   WHEN @Home <> ''
                                        AND @Home IS NOT NULL
                                   THEN @Home
                               END
                   OR Home = CASE
                                 WHEN @Home <> ''
                                      AND @Home IS NOT NULL
                                 THEN @Home
                             END
                   OR Home = CASE
                                 WHEN @Mobile <> ''
                                      AND @Mobile IS NOT NULL
                                 THEN @Mobile
                             END)
                  AND CandidateID <> @CandidateID;
			 END
             

				  IF(@CountryID=0)
				  BEGIN
					SET @CountryID=1; -- Updated By Shailesh
				  END
					

             IF(@CandidateID = 0
                OR @CandidateID IS NULL)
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
					  CompanyID,
					  CountryID,
					  CityID,
					  CandidateRegistrationSourceMasterId,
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
                      GETDATE(),
                      @Password,
                      @Fax,
                      @Mobile,
                      @Home,
                      @Work,
                      @Extension,
                      @CreatedOrModifiedBy,
                      GETDATE(),
                      @CreatedOrModifiedBy,
                      GETDATE(),
                      @IsRAR,
					  @CompanyID,
					  @CountryId,
					  @CityID,
					  @CandidateRegistrationSourceMasterId,
					  @PasswordHashEncoded,
					  @Salt
                     );
                     SET @ID = IDENT_CURRENT('CandidateMaster');
                     IF @ID > 0
                         BEGIN
                             INSERT INTO CandidateResume(CandidateID)
                                    SELECT @ID;
                             --ADD/UPDATE/DEL CANDIDATEPORTAL
                             IF NOT EXISTS
                             (
                                 SELECT 1
                                 FROM CandidatePortal WITH (NOLOCK)
                                 WHERE CandidateID = @ID
                             )
                                 BEGIN  ----- Select * from [CandidatePortal]
                                     INSERT INTO [DBO].[CandidatePortal]
                                     (PortalName,
                                      PortalNameID,
                                      CANDIDATEID,
                                      CreatedDate,
                                      CreatedBy,
                                      ProfileUrl
                                     )
                                     VALUES
                                     ('Rangam Career',
                                      19,
                                      @ID,
              GETDATE(),
                                      @CreatedOrModifiedBy,
                                      NULL
                                     );
                                 END;
                             INSERT INTO CandidateNotificationOnOff
                             ([IsOn],
                              [OnDatetime],
                              [CandidateID],
                              [CompanyID]
                             )
                             VALUES
                             (1,
                              GETDATE(),
                              @ID,
                              @CompanyID
                             );
                             IF @FileContent IS NOT NULL
                                AND @FileContent <> ''
                                 BEGIN			
                                     --SET @FileContent = CAST(@FileContent AS VARBINARY(MAX))
                                     EXEC [dbo].[Beta_Usp_Career_IU_CandidateProfileImage]
                                          @CandidateProfileImageID,
                                          @ID,
                                          @FileName,
                                          @FileExtension,
                                          @FileType,
                                          @FileContent,
                                          @CompanyID;
                                 END;
                         END;
                 END;
             ELSE
                 BEGIN ----------- Update record
                     UPDATE [dbo].[CandidateMaster]
                       SET
                           Prefix = RTRIM(LTRIM(@Prefix)),
                           FirstName = RTRIM(LTRIM(@FirstName)),
                           MiddleName = RTRIM(LTRIM(@MiddleName)),
                           LastName = RTRIM(LTRIM(@LastName))						,
                           --,SSN = RTRIM(LTRIM(@SSN))
                           --,Birthdate = @Birthdate
                           Email = RTRIM(LTRIM(LOWER(@Email))),
                           VerifiedByEmail = @VerifiedByEmail,
                           ProfileUpdatedOn = GETDATE(),
                           Home = @Home,
                           Mobile = @Mobile,
                           WORK = @Work,
                           WorkExt = @Extension,
                           Fax = @Fax,
                           ModifiedBy = @CreatedOrModifiedBy,
                           ModifiedDate = GETDATE(),
                           IsRAR = @IsRAR,
						   CompanyID = @CompanyID,
						   CountryId = @CountryId,
						   CityID = @CityID,
						   CandidateRegistrationSourceMasterId = @CandidateRegistrationSourceMasterId						   
                     WHERE CandidateID = @CandidateID;
                     IF @FileContent IS NOT NULL
                        AND @FileContent <> ''
                         BEGIN
                             --SET @FileContent = CAST(@FileContent AS VARBINARY(MAX))
                             EXEC [dbo].[Beta_Usp_Career_IU_CandidateProfileImage]
                                  @CandidateProfileImageID,
                                  @CandidateID,
                                  @FileName,
                                  @FileExtension,
                                  @FileType,
                                  @FileContent,
                                  @CompanyID;
                         END;
                     SET @ID = @CandidateID;
                 END;

			IF @CandidateJobLocationID IS NOT Null and @CandidateJobLocationID > 0
			BEGIN
			EXEC [dbo].[Beta_usp_IU_CandidatePreferredJobLocation] @CandidateJobLocationID = @CandidateJobLocationID  
					, @CandidateID =@CandidateID
			END;
			 
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

