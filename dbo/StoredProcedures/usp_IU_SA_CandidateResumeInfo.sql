
CREATE PROCEDURE [dbo].[usp_IU_SA_CandidateResumeInfo]
-- =============================================
-- Author		 : SANDIP PATEL
-- Create date	 : 12-10-2017
-- Description	 : Insert/update Candidate ResumeInfo
-- Parameters	 :	
-- Modified By : Sweta Rana
-- Added New Paramter for Insert in CandidateResgirtationForm
--Revised : Brijesh, 11/05/2022, Added ContryID Parameter and passed to candidatemastersp For CAB 7843
--Revised : Brijesh, 18/08/2022, Added City Parameter and passed to candidatemastersp For CAB 8289
--Revised :Briejsh, 14/09/2022, saving candidate referrence cab 8392
--Revised :Briejsh, 02/11/2022, ZIPCODE lenth related change
/*===============================================
--Cahnge History 
--Sr.No        Name             Date                Reason                     Cahnge 
-- 1)     Sunil Jadhav        15 Sep 2022      FK confilct error in        Added If condition to check @ID is > 0
--                                             CandidateContactTxn table  
-- 2)     Brijesh             21 Nov 2022      Saving Countryid and cityid  Passed countryid and cityid,countryid to addressmaster SP
                                               to address master
-- 3)		Vaibhavi Raval	  27 Feb 2023	   Change password to password hash for security : feedback by Pfizer
-- 4)       Sunil Jadhav      22 oct 2023    Ai module Skill detail Prority level    Added A loop and calling a SP to update Priority level in SkillDetailPriorityLevelTable 

--================================================	

										   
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
@Password             NVARCHAR(100)  = NULL,
--CandidatePhone
@Home                 VARCHAR(15)    = NULL,
@Mobile               VARCHAR(15)    = NULL,
@Work                 VARCHAR(15)    = NULL,
@Extension            VARCHAR(10)    = NULL,
@Fax                  VARCHAR(15)    = NULL,
@OtherPhone           VARCHAR(15)    = NULL,
@CreatedOrModifiedBy  INT            = 0,
--CandidateMarriageStatus
-- ,@CandidateMarriageStatusID int=0
@MarriageStatusTypeID INT            = 0,
--CandidateResume
--,@ResumeID int=0
@ResumeLabel          VARCHAR(100)   = NULL,
@HTMLResumeContent    VARCHAR(MAX)  = NULL,
@ResumeContent        VARCHAR(MAX)   = NULL,
@FileName             VARCHAR(300)   = NULL,
@FileExtension        VARCHAR(10)    = NULL,
@FileType             VARCHAR(255)   = NULL,
@FileContent          VARCHAR(MAX) = NULL,
@CreatedDate          DATETIME       = NULL,
--DisplayCandidateResume
-- ,@DisplayCandidateResumeID int=0
--CandidatePortal
-- ,@PortalID int=0
@PortalNameID         INT            = NULL,
@PortalResumeID       VARCHAR(50)    = NULL,
--CandidateFlag
@FlagIDs              VARCHAR(MAX)   = NULL,
@Comment              VARCHAR(MAX)   = NULL,
	
--CandidateAdress
@Address1          VARCHAR(200)   = NULL,
@Address2             VARCHAR(200)   = NULL,
@ZIPCode              NVARCHAR(10)    = NULL,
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
@CountryID INT =1,
@CityID INT =1,
@OtherCandidateSource	   VARCHAR(100) = NULL, --Added by brijesh for CAB 5338
--End:
@PasswordHashEncoded 		NVARCHAR(2048) = NULL,
@Salt						VARBINARY(32) = NULL
AS
     BEGIN
         BEGIN TRY
       -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             BEGIN TRANSACTION;
             DECLARE @ID INT= 0, @CID INT= 0;

			   -- Brijesh/Update CountryID

					IF (@CountryID = 0 OR @CountryID IS NULL)
					BEGIN
					SET 
						@CountryID = 1
					END

             --add/update CandidateMaster
             EXEC dbo.usp_IU_CandidateMaster
                  @CandidateID = 0,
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
                  @Password = @Password,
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
				  @CountryID =@CountryID,
				  @CityID =@CityID,
				  @PasswordHashEncoded = @PasswordHashEncoded,
				  @Salt = @Salt,
                  @ID = @ID OUTPUT;
             SET @CandidateID = @ID;
             IF(@CandidateID <> 0)
                 BEGIN
				 -- add/update candidate source 
					-- added by brijesh cab 8392
					--IF(ISNULL(@ClientID,0) > 0)	
					--BEGIN
					--UPDATE CandidateMaster
					--SET 
     --                   --CandidateSourceMasterID = @CandidateSourceMasterID,
     --                   --CandidateSourceTxnID = @CandidateSourceTxnID,
     --                   ClientID = @ClientID,
					--	OtherCandidateSource = ''		
					--WHERE CandidateID = @CandidateID;

					----INSERT INTO CandidateInfoTracetxn(Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,ModifiedBy,ModifiedDate,SourceComment)
				 ----   SELECT top 1 Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,ModifiedBy,GETDATE(),'usp_IU_SA_CandidateResumeInfo' 
					----FROM Candidatemaster WITH(NOLOCK)
					----WHERE CandidateID = @CandidateID;

					--END
					--ELSE IF (LEN(ISNULL(@OtherCandidateSource,'')) > 0)
					--BEGIN
					--UPDATE CandidateMaster
					--SET 
					-- CandidateSourceMasterID = @CandidateSourceMasterID,
     --                   CandidateSourceTxnID = @CandidateSourceTxnID,
     --                   ClientID = -1,					
     --                   OtherCandidateSource = @OtherCandidateSource		
					--WHERE CandidateID = @CandidateID;

					--INSERT INTO CandidateInfoTracetxn(Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,ModifiedBy,ModifiedDate,SourceComment)
				 --   SELECT top 1 Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,ModifiedBy,GETDATE(),'usp_IU_SA_CandidateResumeInfo' 
					--FROM Candidatemaster WITH(NOLOCK)
					--WHERE CandidateID = @CandidateID;

					--END
					--end added by brijesh cab 8392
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
                          @Address1 = @Address1,
                          @Address2 = @Address2,
                          @ZIPCode = @ZIPCode,
						  @ZIPCodeID = @ZIPCodeID,
                          @AddressID = @AddressID,
						  @CompanyID = @CompanyID,
						  @CountryID = @CountryID,
						  @CityID = @CityID,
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
                                 FROM ResumeSkills WITH (NOLOCK)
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
-----------------------------SkillDetail ---------------------------------------------------------------------
                      IF @SKILLSIDRes > 0
                          BEGIN
							 DELETE FROM SkillDetail WHERE Skillsid = @SKILLSIDRes
                                    DECLARE @SkillsTable TABLE
                                     (ID        INT IDENTITY(1, 1),
                                      SkillName VARCHAR(50)
                                     );
                                     INSERT INTO @SkillsTable(SkillName)
                                            SELECT LTRIM(RTRIM(Data))
                                            FROM dbo.Split(@JobInterests, ',');
                                     BEGIN TRANSACTION;
                                     INSERT INTO SkillMaster(SkillName)
                                            SELECT S.SkillName
                                               FROM @SkillsTable S
                                            WHERE s.SkillName NOT IN
                                            (
                                                SELECT SKILLNAME
                                                FROM SkillMaster SM WITH(NOLOCK)
                                            );
                                     COMMIT TRANSACTION;

DECLARE @OldSkillDetail INT =(SELECT top 1 SkillDetailID FROM [SkillDetail] order by 1 desc)

                                    ; WITH ss
                                          AS(SELECT s.ID,
                                                    S.SkillName,
                                                    ROW_NUMBER() OVER(PARTITION BY s.skillname ORDER BY s.id) sr,
                                                    sm.SkillID
                                             FROM @SkillsTable S
                                                  CROSS APPLY
                                             (
                                                 SELECT SKILLID,
                                                        SKILLNAME
                                                 FROM SkillMaster SM WITH(NOLOCK)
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
                            DECLARE @NewSkillDetail INT =0

           SET  @NewSkillDetail=IDENT_CURRENT('SkillDetail')

   DECLARE @count INT =0,
           @Counter INT =0,
           @SkillDetailID INT =0,
     	   @PriorityLevel INT  =0,
     	   @UserID INT         = 2600

		          IF OBJECT_ID(N'tempdb..#TempSkillDetail') IS NOT NULL
                   DROP TABLE #TempSkillDetail 
                            CREATE TABLE #TempSkillDetail 
                            (
                            ID INT IDENTITY (1,1),
                          [SkillDetailID] [int] NULL,
           	              [SkillID] [int] NULL,
           	              [SkillLevelID] [int] NULL,
           	              [LastUsed] [int] NULL,
           	              [YearsUsed] [numeric](5, 2) NULL
                            )
           
           				 INSERT INTO #TempSkillDetail
           				 SELECT SkillDetailID
						        ,SkillID
           					    ,SkillLevelID
           					    ,LastUsed
           					    ,YearsUsed
           					FROM SkillDetail WHERE SkillDetailID BETWEEN @OldSkillDetail AND @NewSkillDetail
           
				  SET @count= (select count(*) from  #TempSkillDetail)
				  SET @Counter=1


       WHILE ( @Counter <=@count )
              BEGIN                    
                                 SELECT @SkillDetailID=[SkillDetailID]
                                    FROM #TempSkillDetail
                                     WHERE ID=@Counter
                                 
                    			SET @PriorityLevel =( SELECT Max (PriorityLevel)+ 1 FROM SkillDetailPriorityLevel WITH (NOLOCK) 
                    					WHERE SkillDetailID in (SELECT SkillDetailID FROM SkillDetail WITH (NOLOCK) WHERE  SkillsID=@SKILLSIDRes))

								IF @PriorityLevel IS NULL 
										BEGIN 
										SET @PriorityLevel =1
										END 
                             
                    				IF(@SkillDetailID <> 0)
                    				BEGIN
                    					EXEC USP_AI_IU_SkillDetailPriorityLevel @SkillDetailID, @PriorityLevel, @UserID
                    				END

                    SET @Counter=@Counter+1   
	    
         END

      END;
   END;
					--ADD/UPDATE CandidateJobCoachTxn
 					   --IF NOT EXISTS
 					   -- (
 						  -- SELECT 1
 						  -- FROM  CandidateJobCoachTxn WITH (NOLOCK)
 						  -- WHERE CandidateID = @CandidateID
 							 --   AND UserId = @CreatedOrModifiedBy
 					   -- )
 						  --AND EXISTS(Select 1 from UserMaster WITH (NOLOCK) Where Userid  = @CreatedOrModifiedBy and RoleID in (4,5))
 						  -- BEGIN
                       
 								--	INSERT INTO CandidateJobCoachTxn
 								--	  (CandidateID,
 								--	   UserID,
 								--	   RequestTypeID,
 								--	   RequestedDate,
 								--	   ApprovedDate,
 								--	   IsMyJobCoach
 
 								--	)
 								--	VALUES
 								--	(@CandidateID,
 								--	 @CreatedOrModifiedBy,
 								--	 '3',
 								--	 GETDATE(),
 								--	 GETDATE(),
 								--	 1
 								--	);
                        
 					   --END
         --            ------add/update dispaly CandidateResume
		 IF (@HTMLResumeContent IS NOT NULL AND @HTMLResumeContent <>'')
		 BEGIN
                     IF NOT EXISTS (SELECT 1 FROM DisplayCandidateResume WITH (NOLOCK) WHERE CandidateID = @CandidateID ) AND @ResumeContent IS NOT NULL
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
                         END
	    END					 ;

                     --add/update/del CandidateFlag
                     -- Social site
          --           IF @LinkedInProfile IS NOT NULL
          --              AND @LinkedInProfile <> ''
          --               BEGIN
          --                   IF NOT EXISTS
          --                   (
          --                       SELECT 1
          --                       FROM CandidateSocialSite WITH (NOLOCK)
          --                       WHERE @CandidateID <> 0
          --                             AND CandidateId = @CandidateID
          --                   )
          --                       BEGIN
          --INSERT INTO CandidateSocialSite
          --                           (SocialSiteId,
          --                            ProfileUrl,
          --                            CandidateId
          --                           )
          --                           VALUES
          --                           (1,
          --                            @LinkedInProfile,
          --                            @CandidateID
          --                           );
          --                       END;
          --                   ELSE
          --                  BEGIN
          --                           UPDATE CandidateSocialSite
          --                             SET
          --                                 ProfileUrl = @LinkedInProfile
          --                           WHERE CandidateId = @CandidateID;
          --                       END;
          --               END;
                     EXEC @ID = dbo.usp_Candidate_Flags
                          @CandidateID,
                          @FlagIDs,
                          @Comment;

				 
				--IF(@AttachedDocument IS NOT NULL)
				--BEGIN
				-- EXEC Usp_Web_IU_CandidateRegistrationForm
				--    @CandidateRegistrationFormID = @CandidateRegistrationFormID,
				--    @CandidateID = @CandidateID,
				--    @AttachmentName = @AttachmentName,
				--    @AttachedDocument = @AttachedDocument,
				--    @DocumentExtension = @DocumentExtension,
				--    @DocumentType = @DocumentType,
				--    @CompanyID  = @CompanyID
				--  END
				 

                 END;
             COMMIT TRANSACTION;
            
             SELECT @CandidateID AS CandidateID,
                    @WorkSpaceID AS WorkSpaceID,
                    @Password AS [Password];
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

