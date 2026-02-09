

CREATE PROCEDURE [dbo].[usp_AI_IU_SA_CandidateResumeInfo] 
-- ============================================= 
-- Author		 : Anugrah Shrivastava 
-- Create date	 : 22-11-2023 
-- Description	 : Insert/update Candidate ResumeInfo 
-- Parameters	 :	 
--  
/*=============================================== 
 
---------------------------------------------------------------------------------------------------- 
Update History :- 
---------------------------------------------------------------------------------------------------- 
SrNo.              UpdatedDate                    UpdatedBy                     Description 
1                  11 April 2025                 Sunil jadhav            Added Compnay Id to Candidate Resume  
										    
EXEC	 [dbo].[usp_IU_SA_CandidateResumeInfo] 
		@CandidateID = 864546, 
		@Prefix = NULL, 
		@FirstName = N'test', 
		@MiddleName = NULL, 
		@LastName = NULL, 
		@Birthdate = NULL, 
		@Email = NULL, 
		@VerifiedByEmail = NULL, 
		@AdditionalInfo = NULL, 
		@ProfileUpdatedOn = NULL, 
		@Password = NULL, 
		@Home = NULL, 
		@Mobile = N'3333333333', 
		@Work = NULL, 
		@Extension = NULL, 
		@Fax = NULL, 
		@CreatedOrModifiedBy = 66, 
		@CandidateMarriageStatusID = NULL, 
		@MarriageStatusTypeID = NULL, 
		@ResumeID = 844198, 
		@ResumeLabel = N'test for new phone', 
		@ResumeContent = N'"<p>test&nbsp;for new&nbsp;phone</p>"', 
		@HTMLResumeContent = N'"<p>test&nbsp;for new&nbsp;phone</p>"', 
		@CreatedDate=N'11/01/2015', 
		@DisplayCandidateResumeID = 844203, 
		@PortalID = NULL, 
		@PortalName = NULL, 
		@PortalResumeID = NULL, 
		@FlagIDs = NULL, 
		@Comment = NULL, 
		@CandidateRegistrationFormID INT = 0, 
		@AttachmentName       VARCHAR(300)  = NULL, 
		@AttachedDocument  varbinary(max) =NULL, 
		@DocumentExtension    VARCHAR(10)  = NULL, 
		@DocumentType VARCHAR(255)  = NULL, 
		@CreatedModifiedDate Datetime =NULL 
*/ 
-- ============================================= 
 
-- Add the parameters for the stored procedure here		 
@CandidateID          INT            = 0, 
@FirstName            VARCHAR(50)    = NULL, 
@MiddleName           VARCHAR(30)    = NULL, 
@LastName             VARCHAR(50)    = NULL, 
@Email                VARCHAR(255)   = NULL, 
@Mobile               VARCHAR(15)    = NULL, 
@CreatedOrModifiedBy  INT            = 0, 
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
	 
--CandidateAdress 
@Address1          VARCHAR(200)   = NULL, 
@Address2             VARCHAR(200)   = NULL, 
@ZIPCode              NVARCHAR(10)    = NULL, 
@AddressID            INT            = 0, 
@IsRAR                BIT            = 0, 
@CompanyID            INT            = 0, 
@LinkedInProfile      VARCHAR(500)   = NULL, 
 
@ZIPCodeID	 INT = 0, 
@CandidateSourceMasterID INT = NULL, 
@CandidateSourceTxnID INT = NULL, 
@ClientID INT = NULL, 
@CountryID INT =1, 
@CityID INT =1, 
@AdditionalEmails			VARCHAR(1300) = NULL 
AS 
     BEGIN 
         BEGIN TRY 
       -- SET NOCOUNT ON added to prevent extra result sets from 
             SET NOCOUNT ON; 
             --BEGIN TRANSACTION; 
             DECLARE @ID INT= 0, @CID INT= 0; 
			 
 
			 DECLARE @SkillDetailID INT  
 
			-- Brijesh/Update CountryID 
 
				IF (@CountryID = 0 OR @CountryID IS NULL) 
				BEGIN 
				SET  
					@CountryID = 1 
				END 
 
             --add/update CandidateMaster 
             EXEC dbo.usp_AI_IU_CandidateMaster 
                  @CandidateID = @CandidateID, 
                  @Prefix = NULL, 
                  @FirstName = @FirstName, 
                  @MiddleName = @MiddleName, 
                  @LastName = @LastName, 
                    @SSN = NULL, 
                  --@Birthdate = NULL, 
                  @Email = @Email, 
				  @VerifiedByEmail = NULL, 
                  @AdditionalInfo = NULL, 
                  --@ProfileUpdatedOn = NULL, 
                  @Password = NULL, 
                  @Home = NULL, 
                  @Mobile = @Mobile, 
                  @Work = NULL, 
                  @Extension = NULL, 
                  @Fax = NULL, 
                  @OtherPhone = NULL, 
                  @CreatedOrModifiedBy = @CreatedOrModifiedBy, 
                  @IsRAR = @IsRAR, 
                  @CompanyID = @CompanyID, --Added by Drashti on 29th May 2017 
				  @WorkExperienceTypeId = 0, 
				  @ReferralFullName = NULL, 
				  @ReferralEmail = NULL, 
				  @TenantMasterId = NULL, 
				  @CandidateSourceMasterID = @CandidateSourceMasterID, 
				  @ClientID = @ClientID, 
				  @CandidateSourceTxnID = @CandidateSourceTxnID, 
				  @OtherClientJobRestrictTime = NULL, 
				  @CountryID =@CountryID, 
				  @CityID =@CityID, 
				  @PasswordHashEncoded = NULL, 
				  @Salt = NULL, 
                  @ID = @ID OUTPUT; 

             SET @CandidateID = @ID; 
			 --select @CandidateID as C 
             IF(@CandidateID <> 0) 
                 BEGIN 
					IF(ISNULL(@ClientID,0) > 0)	 
					BEGIN 
						UPDATE CandidateMaster 
						SET  
							CandidateSourceMasterID = ISNULL(@CandidateSourceMasterID,CandidateSourceMasterID), 
							CandidateSourceTxnID = ISNULL(@CandidateSourceTxnID,CandidateSourceTxnID), 
							ClientID = ISNULL(@ClientID,ClientID), 
							OtherCandidateSource = ''		 
						WHERE CandidateID = @CandidateID; 
					END 
 
					 
                     SET @ID = 0; 
 
					   EXEC dbo.usp_IU_AddressMaster 
                          @Address1 = @Address1, 
                          @Address2 = @Address2, 
                          @ZIPCode = @ZIPCode, 
						  @ZIPCodeID = @ZIPCodeID, 
                          @AddressID = @AddressID, 
						   
                          @ID = @ID OUTPUT; 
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
						 IF @ID > 0  
						 BEGIN   
                             UPDATE dbo.CandidateContactTxn 
                               SET 
                                   AddressID = @ID 
                             WHERE CandidateID = @CandidateID; 
							 END  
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
                                   PortalNameID = ISNULL(@PortalNameID, PortalNameID), 
                                   PORTALRESUMEID = ISNULL(@PORTALRESUMEID, PORTALRESUMEID) --Commented by Nehal 
                             WHERE CandidateID = @CandidateID; 
                         END; 
                      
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
                              CandidateID, 
							  CompanyID 
                             ) 
                             VALUES 
                             (@ResumeLabel, 
                              @ResumeContent, 
                              @CreatedDate, 
                              @CandidateID, 
							  @CompanyID 
                             ); 
                             SET @ResumeID = IDENT_CURRENT('CandidateResume'); 
           END; 
                             --UPDATE 
                     ELSE 
                     IF @ResumeContent IS NOT NULL 
                         BEGIN 
                             UPDATE [dbo].CandidateResume 
                               SET 
                                   ResumeLabel = ISNULL(RTRIM(LTRIM(@ResumeLabel)),ResumeLabel), 
                                   ResumeContent = ISNULL(@ResumeContent,ResumeContent), 
                                   CreatedDate = ISNULL(@CreatedDate,CreatedDate) 
								 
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
                    --  IF NOT EXISTS 
                    --  ( 
                    --      SELECT 1 
                    --      FROM DisplayCandidateResume WITH (NOLOCK) 
                    --      WHERE CandidateID = @CandidateID 
                    --  ) AND @ResumeContent IS NOT NULL 
                    --      BEGIN 
                    --          --insert 
                    --          INSERT INTO [dbo].DisplayCandidateResume 
                    --          (HTMLResumeContent, 
                    --           CandidateID 
                    --          ) 
                    --          VALUES 
                    --          (@ResumeContent, 
                    --           @CandidateID 
                    --          ); 
                    --      END; 
                    --          --UPDATE 
                    --  ELSE IF @HTMLResumeContent IS NOT NULL 
                    --      BEGIN 
                    --          UPDATE [dbo].DisplayCandidateResume 
                    --            SET 
                    --                HTMLResumeContent = ISNULL(@ResumeContent, HTMLResumeContent) 
                    --          WHERE CandidateID = @CandidateID; 
                    --      END; 
                     --add/update/del CandidateFlag 
                     -- Social site 
                     IF @LinkedInProfile IS NOT NULL 
                        AND @LinkedInProfile <> '' 
                         BEGIN 
                             IF NOT EXISTS 
                             ( 
                                 SELECT 1 
                                 FROM CandidateSocialSite WITH (NOLOCK) 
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
                      
					--SELECT @AdditionalEmails as AE 
 
					 EXEC [usp_IU_CandidateAdditionalEmail] @CandidateID = @CandidateID, @Emails = @AdditionalEmails 
 
                 END; 
             --COMMIT TRANSACTION; 
  
              
         END TRY 
         BEGIN CATCH 
             --IF @@TRANCOUNT > 0 
             --    BEGIN 
             --        ROLLBACK TRANSACTION; 
             --    END; 
             EXEC dbo.uspErrorHandling; 
         END CATCH; 
     END;

GO

