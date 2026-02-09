CREATE PROCEDURE [usp_IU_CandidateResumeInfo_SP]
-- =============================================
-- Author:		nikita
-- Create date: 28-10-2015
-- Description: Insert/update Candidate ResumeInfo
--Revised : Brijesh, 11/05/2022, Added ContryID Parameter and passed to candidatemastersp For CAB 7843
-- Revised	: Brijesh, 24/11/2022, added country and city params to addressmaster SP
-- Revised : Ravisha 28/11/2022, added condition for accomodation entry cab 7554
-- 	Parameters	:	

/*
EXEC	 [dbo].[usp_IU_CandidateResumeInfo]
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
		--@CandidateMarriageStatusID = NULL,
		@MarriageStatusTypeID = NULL,
		--@ResumeID = 844198,
		@ResumeLabel = N'test for new phone',
		@ResumeContent = N'"<p>test&nbsp;for new&nbsp;phone</p>"',
		@HTMLResumeContent = N'"<p>test&nbsp;for new&nbsp;phone</p>"',
		@CreatedDate=N'11/01/2015',
		--@DisplayCandidateResumeID = 844203,
		--@PortalID = NULL,
		--@PortalName = NULL,
		@PortalResumeID = NULL,
		@FlagIDs = NULL,
		@Comment = NULL
*/

-- Update: Vaibhavi on 4 sept 2020 - added candidate category
-- Revised: by vaibhavi raval on 1 Mar 2023 - Change password to password hash for security : feedback by Pfizer
-- Revised: by vaibhavi raval on 23 Mar 2023 - nullable salt : feedback by Pfizer
-- Revised: by vaibhavi raval on 14 Apr 2023 - fix for new encryption for Pfizer
-- Revised :by Kunal Adhikari On 13 July 2023- Added code to insert data in table CandidateInfoTracetxn
-- =============================================
-- Add the parameters for the stored procedure here		
 @CandidateID				INT           = 0,
@Prefix						VARCHAR(10)   = NULL,
@FirstName					VARCHAR(50)   = NULL,
@MiddleName					VARCHAR(30)   = NULL,
@LastName					VARCHAR(50)   = NULL,
@SSN						VARCHAR(250)  = NULL,
@Birthdate					DATETIME      = NULL,
@Email						VARCHAR(255)  = NULL,
@VerifiedByEmail			BIT           = 0,
@AdditionalInfo				VARCHAR(MAX)  = NULL,
@ProfileUpdatedOn			DATETIME      = NULL,
@Password					NVARCHAR(100) = NULL,
--CandidatePhone
@Home						VARCHAR(15)   = NULL,
@Mobile						VARCHAR(15)   = NULL,
@Work						VARCHAR(15)   = NULL,
@Extension					VARCHAR(10)   = NULL,
@Fax						VARCHAR(15)   = NULL,
@OtherPhone					VARCHAR(15)   = NULL,
@CreatedOrModifiedBy		INT           = 0,
--CandidateMarriageStatus
-- ,@CandidateMarriageStatusID int=0
@MarriageStatusTypeID		INT           = 0,
--CandidateResume
--,@ResumeID int=0
@ResumeLabel				VARCHAR(100)  = NULL,
@HTMLResumeContent			VARCHAR(MAX)  = NULL,
@ResumeContent				VARCHAR(MAX)  = NULL,
@CreatedDate				DATETIME      = NULL,
--DisplayCandidateResume
-- ,@DisplayCandidateResumeID int=0
--CandidatePortal
-- ,@PortalID int=0
@PortalNameID				INT           = 1,
@PortalResumeID				VARCHAR(50)   = NULL,
--CandidateFlag
@FlagIDs					VARCHAR(MAX)  = NULL,
@Comment					VARCHAR(MAX)  = NULL,
	
--CandidateAdress
@Address1					VARCHAR(200)  = NULL,
@Address2					VARCHAR(200)  = NULL,
@ZIPCode					NVARCHAR(8)   = NULL,
@AddressID					INT           = 0,
@IsRAR						BIT           = 0,
@CompanyID					INT           = 0, --Added by Drashti on 29th May 2017
@JobCoach					INT           = 0, -- Added by Vaibhavi on 26th Jan 2020 for assigning job coach to candidate when created
@CandidateCategoryMasterID	INT           = 0, --Added by Vaibhavi on 4 Sept 2020 for candidate category
@EmployeeSID				VARCHAR(100)  = NULL, --Added by Vaibhavi on 13 Jan 2021 for timesheet : requested by gerald
@WorkExperienceTypeId		INT = 0,
@ZIPCodeID					INT = 0, --Added by Vaibhavi on 13 May 2021 for allowing same zipcode in multiple city
@CandidateSourceMasterID	INT = 0, --Added by Vaibhavi on 25 Aug 2021 CAB 5338
@OtherCandidateSource		VARCHAR(100) = NULL, --Added by Vaibhavi on 25 Aug 2021 for CAB 5338
@CandidateSourceTxnID		INT = 0, --Added by Vaibhavi on 25 Aug 2021 for CAB 5338
@ClientID					INT = 0, --Added by Vaibhavi on 25 Aug 2021 for CAB 5338
@IsAccomodationRequired		BIT = 0, --Added by Vaibhavi on 7 Dec 2021 for CAB 5347
@AccomodationNotes			VARCHAR(1000) = 0, --Added by Vaibhavi on 7 Dec 2021 for CAB 5347
@LoginTypeID				INT = 0, --Added by Vaibhavi on 21 Dec 2021 for CAB 7547
@IsIntakeCompleted			BIT = 0, --Added by Vaibhavi on 21 Dec 2021 for CAB 7738
@IntakerName				VARCHAR(100) = NULL, --Added by Vaibhavi on 21 Dec 2021 for CAB 7738
@IntakeDate					DATETIME = NULL, --Added by Vaibhavi on 21 Dec 2021 for CAB 7738
@CountryID					INT = 1,
@PasswordHashEncoded 		NVARCHAR(2048) = NULL,
@Salt						NVARCHAR(32) = NULL
--@NewSSN						VARCHAR(250)  = NULL
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
			 IF @CompanyID = 0 OR @CompanyID IS NULL
			 BEGIN
				SET @CompanyID = 1;
			 END
			
			DECLARE @portalName VARCHAR(255)

			SELECT @PortalNameid = PortalNameid,@portalName=PortalNameText FROM PortalNameMaster WITH(NOLOCK)
			WHERE PortalNameText='SourceAbled ATS'
			 
             --add/update CandidateMaster
	  
	  

            IF NOT EXISTS(SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE Email=@Email OR Mobile=@Mobile) 
						AND(@CandidateID = 0 OR @CandidateID IS NULL
					)
			BEGIN ----------  Insert record
			--PRINT 1
				INSERT INTO [dbo].[CandidateMaster] (
					Prefix
					,FirstName
					,MiddleName
					,LastName
					,SSN
					,Birthdate
					,Email
					--,Relocation
					,VerifiedByEmail
					,AdditionalInfo
					,ProfileUpdatedOn
					,Password
					,Fax					
					,Mobile
					,Home
					,WORK
					,WorkExt
					,CreatedBy
					,CreatedDate
					,ModifiedBy
					,ModifiedDate
					,IsRAR 
					,CountryID
					)
				VALUES (
					@Prefix
					,RTRIM(LTRIM(@FirstName))
					,RTRIM(LTRIM(@MiddleName))
					,RTRIM(LTRIM(@LastName))
					,RTRIM(LTRIM(@SSN))
					,@Birthdate
					,RTRIM(LTRIM(LOWER(@Email)))
					--,@Relocation
					,@VerifiedByEmail
					,@AdditionalInfo
					,GETDATE()--@ProfileUpdatedOn--commented by Nehal T - 04/04/2017
					,@Password
					,@Fax					
					,@Mobile
					,@Home
					,@Work
					,@Extension
					,@CreatedOrModifiedBy
					,GETDATE()
					,@CreatedOrModifiedBy
					,GETDATE()
					,@IsRAR
					,@CountryID
					)

				SET @ID = IDENT_CURRENT('CandidateMaster')
			 SET @CandidateID = @ID
			END
			ELSE
			BEGIN
             SET @CandidateID = @CandidateID
			END
			--ELSE
			--BEGIN ----------- Update record
			----PRINT 5
			--SET @CandidateID=(SELECT Candidateid FROM CandidateMaster WITH(NOLOCK) WHERE Email=@Email)
			--	UPDATE [dbo].[CandidateMaster]
			--	SET Prefix = RTRIM(LTRIM(@Prefix))
			--		,FirstName = RTRIM(LTRIM(@FirstName))
			--		,MiddleName = RTRIM(LTRIM(@MiddleName))
			--		,LastName = RTRIM(LTRIM(@LastName))
			--		,SSN = RTRIM(LTRIM(@SSN))
			--		,Birthdate = @Birthdate
			--		,Email = RTRIM(LTRIM(LOWER(@Email)))
			--		,VerifiedByEmail = @VerifiedByEmail
			--		,ProfileUpdatedOn = GETDATE()--@ProfileUpdatedOn--commented by Nehal T - 04/04/2017
			--		,Home = @Home
			--		,Mobile = @Mobile
			--		,WORK = @Work
			--		,WorkExt = @Extension
			--		,Fax = @Fax					
			--		,ModifiedBy = @CreatedOrModifiedBy
			--		,ModifiedDate = GETDATE()
			--		,IsRAR = @IsRAR
			--		,CountryID = @CountryID
			--	WHERE CandidateID = @CandidateID

			--	SET @ID = @CandidateID
			--END
           ;

			--SELECT @Candidateid
     --        IF(@CandidateID <> 0)
     --            BEGIN
					---- add/update candidate source 
					---- added by Vaibhavi on 25 Aug 2021 for CAB 5338					
					--UPDATE CandidateMaster
					--SET 
     --           CandidateSourceMasterID = @CandidateSourceMasterID,
     --                  -- CandidateSourceTxnID = @CandidateSourceTxnID,
     --                  -- ClientID = @ClientID,					
     --                   OtherCandidateSource = @OtherCandidateSource,
     --                   AssignedJobCoach = CASE WHEN @JobCoach > 0 THEN @JobCoach WHEN @JobCoach = 0 AND @CompanyID > 0 THEN @CreatedOrModifiedBy ELSE 0 END									
					--WHERE CandidateID = @CandidateID;

					----INSERT INTO CandidateInfoTracetxn(Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,ModifiedBy,ModifiedDate,SourceComment)
					----SELECT top 1 Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,ModifiedBy,GETDATE(),'usp_IU_CandidateResumeInfo' 
					----FROM Candidatemaster WITH(NOLOCK)
					----WHERE CandidateID = @CandidateID;

					----end added by Vaibhavi on 25 Aug 2021 for CAB 5338
					---- add/update candidate login type
					---- added by Vaibhavi Raval on 21 Dec 2021 for CAB 7547
					----end candidate login type
					----select * from CandidateAccomodationTxn WITH(NOLOCK) where CandidateID = 12271
					---- add/update Candidate Accomodation notes if added by user
					
					--IF NOT EXISTS(SELECT 1 FROM CandidateAccomodationTxn WITH(NOLOCK) WHERE CandidateID = @ID) --AND (@AccomodationNotes IS NOT NULL AND LTRIM(RTRIM(@AccomodationNotes)) <> '')
					--BEGIN
					--PRINT 2
					--	INSERT INTO CandidateAccomodationTxn
					--	(
					--		CandidateID
					--		,IsAccomodationRequired
					--		,CandidateNotes
					--		,CreatedDate
					--		,CreatedBy
					--		,IsActive
					--	)
					--	VALUES
					--	(
					--		@CandidateID,
					--		@IsAccomodationRequired,
					--		@AccomodationNotes,
					--		GETDATE(),
					--		@CreatedOrModifiedBy,
					--		1
					--	)
					--END
					--ELSE IF EXISTS(SELECT 1 FROM CandidateAccomodationTxn WITH(NOLOCK) WHERE CandidateID = @CandidateID) AND 
					--((@IsAccomodationRequired = 1 AND @AccomodationNotes IS NOT NULL AND LTRIM(RTRIM(@AccomodationNotes)) <> '') 
					--OR (@IsAccomodationRequired = 0	)	)
					--BEGIN
					--	UPDATE CandidateAccomodationTxn
					--	SET CandidateNotes = @AccomodationNotes,
					--		IsAccomodationRequired = @IsAccomodationRequired,
					--		ModifiedDate = GETDATE(),
					--		ModifiedBy = @CreatedOrModifiedBy,
					--		IsActive = CASE WHEN @IsAccomodationRequired = 1 THEN 1 ELSE 0 END
					--	WHERE CandidateID = @CandidateID
					--END
					---- end add/update Candidate Accomodation notes if added by user

     --                --ADD/UPDATE/DEL CandidateMarriageStatus
     --                IF NOT EXISTS
     --                (
     --                    SELECT 1
     --                    FROM [CandidateMarriageStatus] WITH (NOLOCK)
     --                    WHERE CandidateID = @CandidateID
     --                )
     --                    BEGIN
					--	 PRINT 3
     --                        IF(@MARRIAGESTATUSTYPEID <> 0)
     --                        --INSERT
     --                            BEGIN
     --                                INSERT INTO [DBO].[CandidateMarriageStatus]
     --                                (MARRIAGESTATUSTYPEID,
     --                                 CANDIDATEID
     --                                )
     --                                VALUES
     --                                (@MARRIAGESTATUSTYPEID,
     --                                 @CANDIDATEID
     --                                );
     --                            END;
     --                    END;
     -- --UPDATE

     --                ELSE
     --                    BEGIN
     --                        IF(@MARRIAGESTATUSTYPEID <> 0)
     --                            BEGIN
     --                                UPDATE [DBO].[CANDIDATEMARRIAGESTATUS]
     --                                  SET
     --                                      MARRIAGESTATUSTYPEID = @MARRIAGESTATUSTYPEID
     --                                WHERE CANDIDATEID = @CANDIDATEID; --and CANDIDATEMARRIAGESTATUSID=@CANDIDATEMARRIAGESTATUSID	
     --                            END;
     --                        ELSE
     --                            BEGIN
     --                                DELETE [DBO].[CANDIDATEMARRIAGESTATUS]
     --                                WHERE CANDIDATEID = @CANDIDATEID; ---CANDIDATEMARRIAGESTATUSID=@CANDIDATEMARRIAGESTATUSID	
     --                            END;
     --                                --SET  @ID=@CANDIDATEMARRIAGESTATUSID
     --                    END;
                     SET @ID = 0;
					   EXEC dbo.usp_IU_AddressMaster_SP
                          @Address1 = @Address1,
                          @Address2 = @Address2,
                          @ZIPCode = @ZIPCode,
						  @ZIPCodeID = 0,
                          @AddressID = @AddressID,
						  @CompanyID = @CompanyID,
						  @CountryID = @CountryID,
						  @CityID = 0,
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
						-- Print 4
                             INSERT INTO [dbo].[CandidateContactTxn]
                             ([AddressID],
                              [CandidateID]
                             )
                             VALUES
                             (@ID,
                              @CandidateID
                             );
                         END;
	
			
			 -- Brijesh/Update CountryID
					IF (@CountryID = 0 OR @CountryID IS NULL)
					BEGIN
					SET 
						@CountryID = (SELECT top 1 ISNULL(S.CountryID,0) FROM CandidateContactTxn CT WITH (NOLOCK) 
											INNER JOIN AddressMaster AM WITH(NOLOCK) ON AM.AddressID = CT.AddressID
											INNER JOIN ZipCodeMaster ZM WITH(NOLOCK) ON ZM.ZIPCodeID = AM.ZIPCodeID
											INNER JOIN CityMaster C WITH(NOLOCK) ON ZM.CityID = C.CityID
											INNER JOIN StateMaster S WITH(NOLOCK) ON S.StateID = C.StateID
											WHERE CT.CandidateID = @CandidateID)
					-- end update CountryID
					END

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
									 PortalName,
                                      PORTALRESUMEID,
                                      CANDIDATEID
                                      --CreatedBy
                                     )
                                     VALUES
                                     (@PortalNameID,
									 @portalName,
                                      @PORTALRESUMEID, --Commented by Nehal
                                      @CANDIDATEID
                                     --0-- @CreatedOrModifiedBy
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
                     --ADD/UPDATE CandidateJobCoachTxn
                  --   IF NOT EXISTS
                  --   (
                  --       SELECT 1
                  --       FROM CandidateJobCoachTxn WITH (NOLOCK)
                  --       WHERE CandidateID = @CandidateID
                  --)
                  --      AND EXISTS
                  --   (
                  --       SELECT 1
                  --       FROM UserMaster WITH (NOLOCK)
                  --       WHERE Userid = @JobCoach
                  --             AND RoleID IN(4, 5)
                  --   )
                  --       BEGIN
                  --           INSERT INTO CandidateJobCoachTxn
                  --           (CandidateID,
                  --            UserID,
                  --            RequestTypeID,
                  --            RequestedDate,
                  --            ApprovedDate,
                  --            IsMyJobCoach
                  --           )
                  --           VALUES
                  --           (@CandidateID,
                  --            @JobCoach,
                  --            '3',
                  --            GETDATE(),
                  --            GETDATE(),
                  --            1
                  --           );
                  --       END;
                  --   ELSE
                  --   IF EXISTS
                  --   (
                  --       SELECT 1
                  --       FROM CandidateJobCoachTxn WITH (NOLOCK)
                  --       WHERE CandidateID = @CandidateID
                  --   )
                  --       BEGIN
                  --           UPDATE CandidateJobCoachTxn
                  --             SET
                  --                 RequestTypeID = '3',
                  --                 RequestedDate = GETDATE(),
                  --                 ApprovedDate = GETDATE(),
                  --                 IsMyJobCoach = 1,
                  --                 UserID = @JobCoach
                  --           WHERE CandidateID = @CandidateID;
                  --       END;
                  --   --add/update CandidateResume
                     IF NOT EXISTS
                     (
                         SELECT 1
                         FROM CandidateResume WITH (NOLOCK)
                         WHERE CandidateID = @CandidateID
                     )
                         BEGIN
                             --insert
                             INSERT INTO [dbo].CandidateResume
                             (ResumeLabel,
                              ResumeContent,
                              CreatedDate,
                              CandidateID
                             )
                             VALUES
                             (RTRIM(LTRIM(@ResumeLabel)),
                              @ResumeContent,
                              ISNULL(@CreatedDate, GETDATE()),
                              @CandidateID
                             );
                         END;
                             --UPDATE

                     ELSE
                         BEGIN
                             UPDATE [dbo].CandidateResume
                               SET
                                   ResumeLabel = RTRIM(LTRIM(@ResumeLabel)),
                           ResumeContent = @ResumeContent,
                                   CreatedDate = @CreatedDate
                     WHERE CandidateID = @CandidateID;
                         END;

                     --add/update dispaly CandidateResume
                     IF NOT EXISTS
                     (
                         SELECT 1
                         FROM DisplayCandidateResume WITH (NOLOCK)
                         WHERE CandidateID = @CandidateID
                     )
                         BEGIN
                             --insert
                             INSERT INTO [dbo].DisplayCandidateResume
                             (HTMLResumeContent,
                              CandidateID
                             )
                             VALUES
                             (@HTMLResumeContent,
                              @CandidateID
                             );
                      END;
                             --UPDATE

                     ELSE
                         BEGIN
                             UPDATE [dbo].DisplayCandidateResume
                               SET
                                   HTMLResumeContent = @HTMLResumeContent
                             WHERE CandidateID = @CandidateID;
                         END;

                     --add/update/del CandidateFlag
                     --EXEC @ID = dbo.usp_Candidate_Flags
                     --     @CandidateID,
                     --     @FlagIDs,
                     --     @Comment;

                     -- candidate category
				 --IF @CandidateCategoryMasterID > 0
     --                    BEGIN
     --                        IF EXISTS
     --                        (
     --                            SELECT 1
     --                            FROM CandidateCategoryTxn WITH (NOLOCK)
     --                            WHERE CandidateID = @CandidateID
     --                        )
     --                            BEGIN
     --                                UPDATE CandidateCategoryTxn
     --                                  SET
     --                                      CandidateCategoryMasterID = CASE
     --                                                                      WHEN CHARINDEX('11', @FlagIDs) > 0
     --                                                                      THEN 5
     --                                                                      ELSE @CandidateCategoryMasterID
     --                                                                  END
     --                                WHERE CandidateID = @CandidateID;
     --                            END;
     --                        ELSE
     --                            BEGIN
     --                                INSERT INTO CandidateCategoryTxn
     --                                VALUES
     --                                (@CandidateCategoryMasterID,
     --                                 @CandidateID
     --                                );
     --                            END;
     --                        IF EXISTS
     --                        (
     --                            SELECT 1
     --                            FROM CandidateFlag WITH (NOLOCK)
     --                            WHERE CandidateID = @CandidateID
     --                                  AND FlagID NOT IN(1, 3, 5, 6, 7)
     --                        )
     --                        AND @CandidateCategoryMasterID = 5
     --                            BEGIN
     --                                UPDATE CandidateFlag
     --                                  SET
     --                                      FlagID = 11,
     --                                      Comment = 'This candidate is set to inactive and is set to uncategorized'
     --                                WHERE CandidateID = @CandidateID;
     --                            END;
     --                        ELSE
     --   IF @CandidateCategoryMasterID = 5
     --                     BEGIN
     --                                INSERT INTO CandidateFlag(CandidateID,FlagID,Comment,CompanyID,[CreatedDate])
     --                                VALUES
     --                                (@CandidateID,
     --                                 11,
     --                                 'This candidate is set to inactive and is set to uncategorized',
     --                                 1,
					--				  GETDATE()
     --                                );
 --                            END;
     --                        ELSE
     --                            BEGIN
     --                          DELETE FROM CandidateFlag
     --                                WHERE CandidateID = @CandidateID
     --                                      AND FlagID = 11;
     --                            END;;
     --                    END;
     --                ELSE
     --              BEGIN
     --                        IF EXISTS
     --                        (
     --                            SELECT 1
     --                            FROM CandidateCategoryTxn WITH (NOLOCK)
     --                            WHERE CandidateID = @CandidateID
     --                        )
     --                            BEGIN
     --                                DELETE FROM CandidateCategoryTxn
     --                                WHERE CandidateID = @CandidateID;
     --                                IF EXISTS
     --                                (
     --                                    SELECT 1
     --                                    FROM CandidateFlag WITH (NOLOCK)
     --                                    WHERE CandidateID = @CandidateID
     --                                          AND FlagID = 11
     --                                )
     --                                    BEGIN
     --                                        DELETE FROM CandidateFlag
     --                                        WHERE CandidateID = @CandidateID
     --                                              AND FlagID = 11;
     --                                    END;
     --                            END;
     --                    END;

				 -- added by Vaibhavi Raval on 8 Mar 2022 - CAB 7738 - Candidate Intake
				 --EXEC @ID = dbo.Usp_IU_CandidateIntake
     --                     @CandidateID,
     --                     @IsIntakeCompleted,
					--	  @IntakerName,
					--	  @IntakeDate,
     --                     @CreatedOrModifiedBy;

                -- END;
           --  SELECT @CandidateID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

