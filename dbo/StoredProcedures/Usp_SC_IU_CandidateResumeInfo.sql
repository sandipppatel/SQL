
CREATE PROCEDURE[Usp_SC_IU_CandidateResumeInfo]
-- =============================================
-- Author		 : SANDIP PATEL
-- Create date	 : 12-10-2017
-- Description	 : Insert/update Candidate ResumeInfo
-- Replicated from : usp_IU_CandidateResumeInfo 
-- Add the parameters for the stored procedure here	
/*-----------------------------------------------------
History
-------	
Author			Date			Description
-----------------------------------------------------
Suchit Khunt	10-06-2022		Comment existing code, replicate the code from usp_IU_CandidateResumeInfo
Suchit Khunt	27-02-2022		Security enhancement
-- =============================================
*/
@CandidateID          INT            = 0,
@Prefix               VARCHAR(10)    = NULL,
@FirstName            VARCHAR(50)    = NULL,
@MiddleName           VARCHAR(30)    = NULL,
@LastName             VARCHAR(50)    = NULL,
@SSN                  VARCHAR(250)   = NULL,
@Birthdate            DATETIME       = NULL,
@Email                VARCHAR(255)   = NULL,
@VerifiedByEmail      BIT            = 0,
@AdditionalInfo       VARCHAR(MAX)   = NULL,
@ProfileUpdatedOn     DATETIME       = NULL, 
@Home                 VARCHAR(15)    = NULL,
@Mobile               VARCHAR(15)    = NULL,
@Work                 VARCHAR(15)    = NULL,
@Extension            VARCHAR(10)    = NULL,
@Fax                  VARCHAR(15)    = NULL,
@OtherPhone           VARCHAR(15)    = NULL,
@CreatedOrModifiedBy  INT            = 0,
@MarriageStatusTypeID INT            = 0,
@ResumeLabel          VARCHAR(100)   = NULL,
@HTMLResumeContent    VARCHAR(MAX)  = NULL,
@ResumeContent        VARCHAR(MAX)   = NULL,
@FileName             VARCHAR(300)   = NULL,
@FileExtension        VARCHAR(10)    = NULL,
@FileType             VARCHAR(255)   = NULL,
@FileContent          VARCHAR(MAX) = NULL,
@CreatedDate          DATETIME       = NULL,
@PortalNameID         INT            = NULL,
@PortalResumeID       VARCHAR(50)    = NULL,
@FlagIDs              VARCHAR(MAX)   = NULL,
@Comment              VARCHAR(MAX)   = NULL,
@Address1             VARCHAR(200)   = NULL,
@Address2             VARCHAR(200)   = NULL,
@ZIPCode              NVARCHAR(8)    = NULL,
@AddressID            INT            = 0,
@IsRAR                BIT            = 0,
@CompanyID            INT            = 0,
@WorkSpaceID          INT            = 0,
@JobInterests         VARCHAR(1000)  = NULL,
@LinkedInProfile      VARCHAR(500)   = NULL,

/*FOR Candidate Registration Form*/
@CandidateRegistrationFormID INT = 0,
@AttachmentName       VARCHAR(300)  = NULL,
@AttachedDocument  varbinary(max) =NULL,
@DocumentExtension    VARCHAR(10)  = NULL,
@DocumentType VARCHAR(255)  = NULL,
@WorkExperienceTypeId INT = 0,
@ZIPCodeID	 INT = 0,

--Start: Added by Suchit - AS it is used in Client Portal. Do not comment it.
@ReferralFullName nvarchar(128) = NULL,
@ReferralEmail nvarchar(128) = NULL,
@TenantMasterId INT = NULL,
@CandidateSourceMasterID INT = NULL,
@ClientID INT = NULL,
@CandidateSourceTxnID INT = NULL,
@OtherClientJobRestrictTime DATETIME = NULL,
--End:

@CountryID INT = 1,
@PasswordHashEncoded VARBINARY(128) = NULL,
@Salt VARBINARY(32) = NULL

AS 
     BEGIN
         BEGIN TRY
       -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             BEGIN TRANSACTION;
             DECLARE @ID INT= 0, @CID INT= 0;
             --add/update CandidateMaster
             EXEC dbo.Usp_SC_IU_CandidateMaster
                  @CandidateID = @CandidateID,
                  @Prefix = @Prefix,
                  @FirstName = @FirstName,
                  @MiddleName = @MiddleName,
                  @LastName = @LastName,
                  @SSN = NULL,
                  --@Birthdate = NULL,
                  @Email = @Email,
                  @VerifiedByEmail = @VerifiedByEmail,
                  @AdditionalInfo = @AdditionalInfo,
                  --@ProfileUpdatedOn = NULL, 
                  @Home = @Home,
                  @Mobile = @Mobile,
                  @Work = @Work,
                  @Extension = @Extension,
                  @Fax = @Fax,
                  @OtherPhone = @OtherPhone,
                  @CreatedOrModifiedBy = @CreatedOrModifiedBy,
                  @IsRAR = @IsRAR,
                  @CompanyID = @CompanyID, --Added by Drashti on 29th May 2017
				  @WorkExperienceTypeId = @WorkExperienceTypeId,
				  @ReferralFullName = @ReferralFullName,
				  @ReferralEmail = @ReferralEmail,
				  @TenantMasterId = @TenantMasterId,
				  @CandidateSourceMasterID = @CandidateSourceMasterID,
				  @ClientID = @ClientID,
				  @CandidateSourceTxnID = @CandidateSourceTxnID,
				  @OtherClientJobRestrictTime = @OtherClientJobRestrictTime,
				  @CountryID = @CountryID,
				  @PasswordHashEncoded = @PasswordHashEncoded,
					  @Salt = @Salt,
                  @ID = @ID OUTPUT;
             SET @CandidateID = @ID;
             IF(@CandidateID <> 0)
                 BEGIN
                     --ADD/UPDATE/DEL CandidateMarriageStatus
                     IF NOT EXISTS
                     (
                         SELECT 1
                         FROM [CandidateMarriageStatus] WITH (NOLOCK)
                         WHERE CandidateID = @CandidateID
                     )
                         BEGIN
                             IF(@MARRIAGESTATUSTYPEID <> 0)
                             --INSERT
                                 BEGIN
                                     INSERT INTO [DBO].[CandidateMarriageStatus]
                                     (MARRIAGESTATUSTYPEID,
                                      CANDIDATEID
                                     )
                                     VALUES
                                     (@MARRIAGESTATUSTYPEID,
                                      @CANDIDATEID
                                     );
                                 END;
                         END;
                             --UPDATE

                     ELSE
                         BEGIN
                             IF(@MARRIAGESTATUSTYPEID <> 0)
                                 BEGIN
                                     UPDATE [DBO].[CANDIDATEMARRIAGESTATUS]
                                       SET
                                           MARRIAGESTATUSTYPEID = @MARRIAGESTATUSTYPEID
                                     WHERE CANDIDATEID = @CANDIDATEID; --and CANDIDATEMARRIAGESTATUSID=@CANDIDATEMARRIAGESTATUSID	
                                 END;
                             ELSE
                                 BEGIN
                                     DELETE [DBO].[CANDIDATEMARRIAGESTATUS]
                                     WHERE CANDIDATEID = @CANDIDATEID; ---CANDIDATEMARRIAGESTATUSID=@CANDIDATEMARRIAGESTATUSID	
                                 END;
                 --SET  @ID=@CANDIDATEMARRIAGESTATUSID
                         END;
                     SET @ID = 0;
                     EXEC dbo.usp_IU_AddressMaster
                          @Address1,
                          @Address2,
                          @ZIPCode,
						  @ZIPCodeID,
                          @AddressID,
                          @ID OUTPUT;
                     IF(@ID <> 0
                        AND @ID IS NOT NULL
                        AND NOT EXISTS
                       (
                           SELECT 1
                           FROM CandidateContactTxn WITH (NOLOCK)
                           WHERE CandidateID = @CandidateID
                       ))
                         BEGIN
                             INSERT INTO [dbo].[CandidateContactTxn]
                             ([AddressID],
                              [CandidateID]
                             )
                             VALUES
                             (@ID,
                              @CandidateID
                             );
                         END;
                     ELSE
                         BEGIN
                             UPDATE dbo.CandidateContactTxn
                               SET
                                   AddressID = @ID
                             WHERE CandidateID = @CandidateID;
                         END; 

                     --ADD/UPDATE/DEL CANDIDATEPORTAL
                     IF NOT EXISTS
                     (
                         SELECT 1
                         FROM CandidatePortal WITH (NOLOCK)
                         WHERE CandidateID = @CandidateID
                     )
                         BEGIN
                             IF(@PortalNameID <> 0
                                AND @PortalNameID IS NOT NULL
                             --Commented by Nehal
                             --AND @PORTALRESUMEID <> ''
                             --AND @PORTALRESUMEID IS NOT NULL
                             )
                             --INSERT
                                 BEGIN
                                     INSERT INTO [DBO].[CandidatePortal]
                                     (PortalNameID,
                                      PORTALRESUMEID,
                                      CANDIDATEID,
                                      CreatedBy
                                     )
                                     VALUES
                                     (@PortalNameID,
                                      @PORTALRESUMEID, --Commented by Nehal
                                      @CANDIDATEID,
                                      @CreatedOrModifiedBy
                                     );
                                 END;
                         END;
                             --update

                     ELSE
                         BEGIN
                             UPDATE [DBO].[CANDIDATEPORTAL]
                               SET
                                   PortalNameID = @PortalNameID,
                                   PORTALRESUMEID = @PORTALRESUMEID --Commented by Nehal
                             WHERE CandidateID = @CandidateID;
                         END;
                     --ADD ONLY CANDIDATE SUBMISSION RESUME
                     --IF(NOT EXISTS
                     --  (
                     --      SELECT 1
                     --      FROM [dbo].SubmissionResume
                     --      WHERE CandidateID = @CandidateID
                     --  ))
                     --    BEGIN

                     IF(@FileContent IS NOT NULL
                        AND @FileContent <> '')
                         BEGIN
                             INSERT INTO [dbo].SubmissionResume
                             (CandidateID,
                              [FileName],
           FileExtension,
                              FileType,
                              FileContent,
                              CreatedBy,
                              CreatedDate,
                              ModifiedBy,
                              ModifiedDate,
                              CompanyID--Added by Drashti on 31st may 2017
                             )
                             VALUES
                             (@CandidateID,
                              REPLACE(@FileName, ',', ''),
                              @FileExtension,
                              @FileType,
                              CAST(@FileContent AS VARBINARY(MAX)),
                              @CreatedOrModifiedBy,
                              GETDATE(),
                           @CreatedOrModifiedBy,
                              GETDATE(),
                              @CompanyID--Added by Drashti on 31st may 2017				
                             );
                         END;
                     --END;
                     --add/update CandidateResume
                     DECLARE @ResumeID INT= 0;
                     IF NOT EXISTS
                     (
                         SELECT 1
                         FROM CandidateResume WITH (NOLOCK)
                         WHERE CandidateID = @CandidateID
                     ) --AND @ResumeContent IS NOT NULL
                         BEGIN
                             --insert
                             INSERT INTO [dbo].CandidateResume
                             (ResumeLabel,
                              ResumeContent,
                              CreatedDate,
                              CandidateID
                             )
                             VALUES
                             (@ResumeLabel,
                              @ResumeContent,
                              @CreatedDate,
                              @CandidateID
                             );
                             SET @ResumeID = IDENT_CURRENT('CandidateResume');
                         END;
                             --UPDATE
                     ELSE
                     IF @ResumeContent IS NOT NULL
                         BEGIN
                             UPDATE [dbo].CandidateResume
                               SET
                                   ResumeLabel = RTRIM(LTRIM(@ResumeLabel)),
                                   ResumeContent = @ResumeContent,
                                   CreatedDate = @CreatedDate
                             WHERE CandidateID = @CandidateID;
                             SELECT @ResumeID = ResumeID
                             FROM CandidateResume WITH (NOLOCK)
                             WHERE CandidateID = @CandidateID;
                         END
				 ELSE IF @ResumeContent IS NULL
				    BEGIN
                             SELECT @ResumeID = ResumeID
                             FROM CandidateResume WITH (NOLOCK)
                             WHERE CandidateID = @CandidateID;
				    END


                     IF @ResumeID > 0
                         BEGIN
                             DECLARE @SKILLSIDRes INT= 0;
                             IF NOT EXISTS
                             (
                                 SELECT 1
                                 FROM ResumeSkills
                                 WHERE ResumeID = @ResumeID
                             )
                                 BEGIN
                                     INSERT INTO ResumeSkills(ResumeID)
                                 VALUES(@ResumeID);
                                     SET @SKILLSIDRes = IDENT_CURRENT('ResumeSkills');
                                 END
						ELSE
						   BEGIN
							 SELECT @SKILLSIDRes = SkillsID  from ResumeSkills WHERE ResumeID = @ResumeID 
						   END;

                             IF @SKILLSIDRes > 0
                        BEGIN
							 DELETE FROM SkillDetail WHERE Skillsid = @SKILLSIDRes
                                    DECLARE @SkillsTable TABLE
                                     (ID        INT IDENTITY(1, 1),
                                      SkillName VARCHAR(50)
                                     );
                                     INSERT INTO @SkillsTable(SkillName)
                                            SELECT LTRIM(RTRIM(Data))
                                            FROM dbo.Udf_SC_Split(@JobInterests, ',');
                                     BEGIN TRANSACTION;
                                     INSERT INTO SkillMaster(SkillName)
                                            SELECT S.SkillName
    FROM @SkillsTable S
                                            WHERE s.SkillName NOT IN
                                            (
                                                SELECT SKILLNAME
                                                FROM SkillMaster SM
                                            );
                                     COMMIT TRANSACTION;
                                     WITH ss
                                          AS(SELECT s.ID,
                                                    S.SkillName,
                                                    ROW_NUMBER() OVER(PARTITION BY s.skillname ORDER BY s.id) sr,
                                                    sm.SkillID
                                             FROM @SkillsTable S
                                                  CROSS APPLY
                                             (
                                                 SELECT SKILLID,
                                                        SKILLNAME
                                                 FROM SkillMaster SM
                                                 WHERE PATINDEX(S.SkillName, SM.SkillName) >= 1
                                             ) SM)
                                          INSERT INTO SkillDetail
                                          (SkillsID,
                                           SkillID,
                                           SkillLevelID,
                                           LastUsed,
                                           YearsUsed
                                          )
                                                 SELECT @SKILLSIDRes,
                                                        ss.SkillID,
                                                        1,
                                                        NULL,
                                                        NULL
                                                 FROM ss
                                                 WHERE ss.sr = 1;
                                 END;
                         END;
					--ADD/UPDATE CandidateJobCoachTxn
 					   IF NOT EXISTS
 					    (
 						   SELECT 1
 						   FROM  CandidateJobCoachTxn WITH (NOLOCK)
 						   WHERE CandidateID = @CandidateID
 							    AND UserId = @CreatedOrModifiedBy
 					    )
 						  AND EXISTS(Select 1 from UserMaster WITH (NOLOCK) Where Userid  = @CreatedOrModifiedBy and RoleID in (4,5))
 						   BEGIN
                       
 									INSERT INTO CandidateJobCoachTxn
 									  (CandidateID,
 									   UserID,
 									   RequestTypeID,
 									   RequestedDate,
 									   ApprovedDate,
 									   IsMyJobCoach
 
 									)
 									VALUES
 									(@CandidateID,
 									 @CreatedOrModifiedBy,
 									 '3',
 									 GETDATE(),
 									 GETDATE(),
 									 1
 									);
                        
 					   END
                     ------add/update dispaly CandidateResume
                     IF NOT EXISTS
                     (
                         SELECT 1
                         FROM DisplayCandidateResume WITH (NOLOCK)
           WHERE CandidateID = @CandidateID
                     ) AND @ResumeContent IS NOT NULL
                         BEGIN
                             --insert
                             INSERT INTO [dbo].DisplayCandidateResume
                             (HTMLResumeContent,
                              CandidateID
                             )
                             VALUES
                             (@ResumeContent,
                              @CandidateID
                             );
                         END;
                             --UPDATE
                     ELSE IF @HTMLResumeContent IS NOT NULL
                         BEGIN
                             UPDATE [dbo].DisplayCandidateResume
                               SET
                                   HTMLResumeContent = @ResumeContent
                             WHERE CandidateID = @CandidateID;
                         END;
                     --add/update/del CandidateFlag
                     -- Social site
                     IF @LinkedInProfile IS NOT NULL
                        AND @LinkedInProfile <> ''
                         BEGIN
                             IF NOT EXISTS
                             (
                                 SELECT 1
                                 FROM CandidateSocialSite
                                 WHERE @CandidateID <> 0
                                       AND CandidateId = @CandidateID
                             )
                                 BEGIN
          INSERT INTO CandidateSocialSite
                                     (SocialSiteId,
                                      ProfileUrl,
                                      CandidateId
                                     )
                                     VALUES
                                     (1,
                                      @LinkedInProfile,
                                      @CandidateID
                                     );
                                 END;
                             ELSE
                                 BEGIN
                                     UPDATE CandidateSocialSite
                                       SET
                                           ProfileUrl = @LinkedInProfile
                                     WHERE CandidateId = @CandidateID;
                                 END;
                         END;
                     EXEC @ID = dbo.Usp_SC_Candidate_Flags
                          @CandidateID,
                          @FlagIDs,
                          @Comment;

				 
				IF(@AttachedDocument IS NOT NULL)
				BEGIN
				 EXEC Usp_Web_IU_CandidateRegistrationForm
				    @CandidateRegistrationFormID = @CandidateRegistrationFormID,
				    @CandidateID = @CandidateID,
				    @AttachmentName = @AttachmentName,
				    @AttachedDocument = @AttachedDocument,
				    @DocumentExtension = @DocumentExtension,
				    @DocumentType = @DocumentType,
				    @CompanyID  = @CompanyID
				  END
				 

                 END;
             COMMIT TRANSACTION;
            
             SELECT @CandidateID AS CandidateID,
                    @WorkSpaceID AS WorkSpaceID,
                    'todo for tsc' AS [Password];
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 BEGIN
                     ROLLBACK TRANSACTION;
                 END;
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

