CREATE PROCEDURE [Usp_Service_IU_Candidate_ResumeTab_RchilliParse_PastCandidates_SP]
-- =============================================
--		Author : Sweta Rana
-- Create date : 18-08-2021
-- Description : Insert/update Candidate ResumeInfo to parse using Rchilli for Past Candidates
-- Revised : Brijesh, 30/08/2022, Insert candidatesource and candidatesourcetxn
-- Revised : Vaibhavi on 6 Oct 2022 - To add candidate code - CAB 8070
-- Revised : Ravisha on 23/1/2023 - to add city for candidate CAB 8704
-- Revised: by vaibhavi raval on 1 Mar 2023 - Change password to password hash for security : feedback by Pfizer
-- Revised :by Kunal Adhikari On 13 July 2023- Added code to insert data in table CandidateInfoTracetxn
-- =============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- 1)         Sunil Jadhav       22 oct 2023    Ai module Skill detail Prority level    Added A loop and calling a SP to update Priority level in SkillDetailPriorityLevelTable 
-- =============================================
	-- Add the parameters for the stored procedure here		
	@CandidateID INT = 0
	--Source/Portal Information
	,@PortalNameID INT=NULL
	,@PortalResumeID VARCHAR(50) = NULL
	,@ProfileUpdatedOn DATETIME = NULL
	--Personal Information
	,@Prefix VARCHAR(10) = NULL
	,@FirstName VARCHAR(50) = NULL
	,@MiddleName VARCHAR(30) = NULL
	,@LastName VARCHAR(50) = NULL
	,@Email VARCHAR(255) = NULL
	,@AdditionalEmails VARCHAR(MAX)=NULL
	,@VerifiedByEmail BIT = 0
	--CandidatePhone
	,@Mobile VARCHAR(15) = NULL
	,@Home VARCHAR(15) = NULL
	,@Work VARCHAR(15) = NULL
	,@WorkExt VARCHAR(10) = NULL	
	,@SSN VARCHAR(250) = NULL
	,@Birthdate DATETIME = NULL
	,@MarriageStatusTypeID INT = 0
	,@VisaID VARCHAR(50) = NULL
	,@VisaExpiryDate DATETIME = NULL
	,@VisaNote VARCHAR(500) = NULL
	--Contact Information & Notes
	,@Address1 VARCHAR(200) = NULL
	,@Address2 VARCHAR(200) = NULL
	,@ZIPCode VARCHAR(20) = NULL
	,@ZIPCodeID INT= NULL
	,@AddressID INT = 0
	,@AdditionalInfo VARCHAR(MAX)=NULL

	--Professional Information
	,@ExperiencesID INT = 0
	,@ExperienceDetailID INT = 0
	,@TotalYears NUMERIC(5, 2) = NULL
	,@USExperience NUMERIC(5, 2) = NULL
	,@ExperienceNotes VARCHAR(MAX) = NULL
	,@JobSearchPriorityID INT = NULL
	,@ExperienceJobTitleID INT = 0
	,@JobTitleID INT = 0	
	,@JobTitleText VARCHAR(250)
	,@JobTypeIDs VARCHAR(MAX) = NULL
	
	,@MinSalary NUMERIC(18, 2) = 0
	,@MaxSalary NUMERIC(18, 2) = 0
	,@IsNegotiable BIT = 0
	,@PayRateTypeID INT = NULL
	
	--Education Information
	
	,@DegreeName VARCHAR(255) = NULL
	,@InstitutionName VARCHAR(255) = NULL
	,@PassingYear INT = NULL
	,@EducationDetails VARCHAR(max) = NULL
	
		--Resume Detail
	,@ResumeID INT = 0
	,@ResumeLabel VARCHAR(100) = NULL
	,@HTMLResumeContent VARCHAR(MAX) = NULL
	,@ResumeContent	VARCHAR(MAX) = NULL
	,@ResumeCreatedDate DATETIME = NULL
	
	,@IsRARTSC BIT = 0
	,@Password NVARCHAR(100) = NULL
	,@CreatedOrModifiedBy INT = 0
	,@CompanyID INT=NULL
	,@SkillsID INT = 0
	,@CountryID INT=0
	,@Skills CandidateSkillsType READONLY
	,@SubmittedResumes CandidateSubmittedResumeType READONLY
	,@CandidateSourceMasterID INT = NULL
    ,@CandidateSourceTxnID INT = NULL
	,@CityName nvarchar(300) = NULL
	,@PasswordHashEncoded 	NVARCHAR(2048) = NULL
	,@Salt			VARBINARY(32) = NULL

AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

		DECLARE @ID INT = 0 , @CityID INT = NULL
		DECLARE @CandidateExistID INT = 0,@VisaIDInt INT=0
		DECLARE @SPCandidateSourceTxnID INT ,@CandidateSourceText VARCHAR(100)
		DECLARE @UserName VARCHAR(25)

	
		SET @UserName=(SELECT TOP 1 DisplayUserName FROM SourceAbled.DBO.UserMaster WITH(NOLOCK) WHERE Userid=@CreatedOrModifiedBy)

		SET @CreatedOrModifiedBy=(SELECT TOP 1 Userid FROM UserMaster WITH(NOLOCK) WHERE DisplayUserName=@UserName)

		IF @CountryID IS NULL OR @CountryID='' OR @CountryID=0
		BEGIN
		SET @CountryID=1
		END
		

		SET @CandidateSourceMasterID = CASE WHEN ISNULL(@CandidateSourceMasterID,0) = 0 THEN 12 ELSE @CandidateSourceMasterID END
		IF(@VisaID IS NOT NULL)
			BEGIN
				SELECT TOP 1 @VisaIDInt=VisaID FROM VisaMaster WITH(NOLOCK) WHERE Visaname like '%'+@VisaID+'%'
			END

			SELECT @CandidateSourceText=(SELECT [SourceText] FROm SourceAbled.dbo.CandidateSourceTxn WITH(NOLOCK) WHERE CandidateSourceTxnID= @CandidateSourceTxnID)
			SELECT @SPCandidateSourceTxnID=(SELECT CandidateSourceTxnID  FROM CandidateSourceTxn WITH(NOLOCK) WHERE [SourceText]=@CandidateSourceText)

			DECLARE @portalName VARCHAR(255)

		SELECT @PortalNameid = PortalNameid,@portalName=PortalNameText FROM PortalNameMaster WITH(NOLOCK)
		WHERE PortalNameText='SourceAbled ATS'

			--SET  @ZIPCodeID=(SELECT Top 1 zipcodeid from Zipcodemaster WITH(NOLOCK) WHERE zipcode=@ZIPCode)
		--Select top 1 @CandidateExistID=CandidateID from CandidateMaster cand With (Nolock) where 		
		--(Email =CASE WHEN @Email<>'' AND @Email IS NOT NULL THEN @Email END
		--OR
		--Mobile=CASE WHEN @Mobile<>'' AND @Mobile IS NOT NULL THEN @Mobile END
		--OR 
		--Home = CASE WHEN @Mobile<>'' AND @Mobile IS NOT NULL THEN @Mobile END					
		--)
		--and
		--CandidateID<>@CandidateID

		IF(@CandidateExistID=0)
				BEGIN
					--EXEC dbo.Beta_usp_IU_CandidateMaster 
					--	@CandidateID
					--	,@Prefix
					--	,@FirstName
					--	,@MiddleName
					--	,@LastName
					--	,@SSN
					--	,@Birthdate
					--	,@Email			
					--	,@VerifiedByEmail
					--	,@AdditionalInfo			
					--	,@ProfileUpdatedOn
					--	,@Password
					--	,@Home
					--	,@Mobile
					--	,@Work
					--	,@WorkExt
					--	,@CreatedOrModifiedBy
					--	,@IsRARTSC
					--	,@CompanyID 
					--	,1
					--	,@ID OUTPUT

			IF NOT EXISTS(SELECT 1 FROm CandidateMaster WITH(NOLOCK) WHERE Email=@Email OR Mobile=@Mobile) AND (@CandidateID = 0 OR @CandidateID IS NULL)
			BEGIN ----------  Insert record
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
					--,Fax					
					,Mobile
					,Home
					,WORK
					,WorkExt 
					,CreatedBy
					,CreatedDate
					,ModifiedBy
					,ModifiedDate
					,CompanyID
					,CandidateSourceMasterID
					,CandidateSourceTxnID
					,CountryID
					,PasswordHashEncoded
					,Salt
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
					--,@Fax					
					,@Mobile
					,@Home
					,@Work
					,@WorkExt
					,@CreatedOrModifiedBy
					,GETDATE()
					,@CreatedOrModifiedBy
					,GETDATE()
					,1--@CompanyID
					,@CandidateSourceMasterID
					,@SPCandidateSourceTxnID
					,@CountryID
					,@PasswordHashEncoded
					,@Salt
					)

					--INSERT INTO CandidateInfoTracetxn(Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,CreatedBy,CreatedDate,SourceComment)
					--SELECT top 1 Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,CreatedBy,CreatedDate,'Usp_Service_IU_Candidate_ResumeTab_RchilliParse_PastCandidates'
					--FROM CandidateMaster WITH(NOLOCK) ORDER by 1 DESC

				SET @ID = IDENT_CURRENT('CandidateMaster')
			END
		--ELSE
		--	BEGIN ----------- Update record
		--	SET @CandidateID=(SELECT Candidateid FROM CandidateMaster WITH(NOLOCK)WHERE Email=@Email)
		--		UPDATE [dbo].[CandidateMaster]
		--		SET Prefix = RTRIM(LTRIM(@Prefix))					
		--			,Birthdate = @Birthdate
		--			,AdditionalInfo=@AdditionalInfo
		--			,ProfileUpdatedOn = GETDATE()--@ProfileUpdatedOn--commented by Nehal T - 04/04/2017
		--			,ModifiedBy = @CreatedOrModifiedBy
		--			,ModifiedDate = GETDATE()
		--			,CompanyID=@CompanyID
		--			,CountryID=@CountryID
		--		WHERE CandidateID = @CandidateID

		--		--INSERT INTO CandidateInfoTracetxn(Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,ModifiedBy,ModifiedDate,SourceComment)
		--	 --   SELECT top 1 Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,ModifiedBy,GETDATE(),'Usp_Service_IU_Candidate_ResumeTab_RchilliParse_PastCandidates' 
		--		--FROM Candidatemaster WITH(NOLOCK)
		--		--WHERE CandidateID = @CandidateID

		--		SET @ID = @CandidateID
		--	END
					SET @CandidateID=@ID
					--SELECT @CandidateID as CandidateID,@CandidateExistID as CandidateExistID
				END
			ELSE
				BEGIN
					SET @CandidateID=@CandidateExistID
					--SELECT @CandidateID as CandidateID,@CandidateExistID as CandidateExistID
				END
		--SELECT @CandidateID as CandidateID,@CandidateExistID as CandidateExistID
		IF (@CandidateID>0)
			BEGIN
			-- Candidate Code
			DECLARE @FL CHAR(1), @LL CHAR(1), @Code VARCHAR(100);
            DECLARE @L INT= 0;
            IF @FirstName IS NOT NULL AND @FirstName <> ''
                BEGIN
                    SET @FL = UPPER((SELECT SUBSTRING(RTRIM(LTRIM(@FirstName)), 0, 2)));
                END;
            IF @LastName IS NOT NULL AND @LastName <> ''
                BEGIN
                    SET @LL = UPPER((SELECT SUBSTRING(RTRIM(LTRIM(@LastName)), 0, 2)));
                END;
			SET @L = CASE WHEN @CandidateID <> 0 THEN (SELECT LEN(@CandidateID)) ELSE 0 END;
            IF @CandidateID <> 0
                BEGIN
                    SET @Code =
                    (
                        SELECT(@FL + SUBSTRING(CONVERT( VARCHAR(255), NEWID()), 0, (8-@L)) + @LL) + CAST(@CandidateID AS VARCHAR)
                    );
                END;
            ELSE
                BEGIN
                    SET @Code =
                    (
                        SELECT(@FL + SUBSTRING(CONVERT( VARCHAR(255), NEWID()), 0, (8-@L)) + @LL) + CAST(@CandidateID AS VARCHAR)
                    );
                END;
            IF EXISTS (SELECT 1 FROM CandidateMaster WITH (NOLOCK) WHERE CandidateCode = @Code)
                BEGIN
                    SET @Code =
                    (
                        SELECT(@FL + SUBSTRING(CONVERT( VARCHAR(255), NEWID()), 0, (8-@L)) + @LL) + CAST(@CandidateID AS VARCHAR)
                    );
                END;
            IF (SELECT CandidateCode FROM CandidateMaster WITH (NOLOCK) WHERE CandidateID = @CandidateID) IS NULL
                OR (SELECT CandidateCode FROM CandidateMaster WITH (NOLOCK) WHERE CandidateID = @CandidateID) = ''
                BEGIN
                    UPDATE [dbo].[CandidateMaster]
           SET CandidateCode = @Code
                    WHERE CandidateID = @ID;

				--INSERT INTO CandidateInfoTracetxn(Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,ModifiedBy,ModifiedDate,SourceComment)
			 --   SELECT top 1 Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,ModifiedBy,GETDATE(),'Usp_Service_IU_Candidate_ResumeTab_RchilliParse_PastCandidates' 
				--FROM Candidatemaster WITH(NOLOCK)
				--WHERE CandidateID = @ID

                END;
				
		     --Candidate Notes
				IF (@AdditionalInfo IS NOT NULL OR @AdditionalInfo<>'')
					BEGIN
						IF NOT EXISTS (SELECT 1 FROM [CandidateNotes] WITH (NOLOCK) WHERE CandidateID = @CandidateID)
							BEGIN
							--INSERT				
								INSERT INTO [DBO].[CandidateNotes] (CandidateID,Notes,CompanyID)
								VALUES (@CandidateID,@AdditionalInfo,@CompanyID)									
							END
						--UPDATE
						ELSE
							BEGIN
								UPDATE [DBO].CandidateNotes
									SET Notes = @AdditionalInfo									
								WHERE CandidateID = @CandidateID
							END
					END
				--ELSE
				--	BEGIN
				--		DELETE [DBO].[CandidateNotes]
				--			WHERE CandidateID = @CandidateID
				--	END
				--insert/update CandidateAdditionalEmail
				DECLARE @tblEmail TABLE(rowId INT,Email varchar(255))
				INSERT INTO @tblEmail
				SELECT * FROM Split(@AdditionalEmails, ',') 
			
			    DELETE FROM CandidateAdditionalEmail
				WHERE CandidateID= @CandidateID
					AND AdditionalEmail NOT IN (SELECT Email FROM @tblEmail)
				
				DELETE FROM @tblEmail
				WHERE Email in(SELECT AdditionalEmail FROM CandidateAdditionalEmail WITH(NOLOCK)
					WHERE CandidateID=@CandidateID)

			    INSERT INTO CandidateAdditionalEmail(CandidateID,AdditionalEmail,CompanyID)
                SELECT @CandidateID,Email,@CompanyID
					FROM @tblEmail
				--End of insert/update CandidateAdditionalEmail

				
				--Address Master
				SET @ID=0			

				SELECT @AddressID=AddressID 
					FROM CandidateContactTxn WITH(NOLOCK)
						WHERE CandidateID = @CandidateID
									
						IF(@ZIPCodeID = 0)
							BEGIN		
								SELECT TOP 1 @ZIPCodeID = ZIPCodeID FROM ZIPCodeMaster WITH (NOLOCK) 
								WHERE  ZIPCode = RTRIM(LTRIM(@ZIPCode)) 		
							END
						IF(@CityName IS NOT NULL AND @CityName <> '' AND @CountryID IS NOT NULL)
						BEGIN
							SELECT @CityID = CityID FROM CityMaster cm WITH(NOLOCK)
													 INNER JOIN StateMaster sm WITH (NOLOCK) ON sm.StateID = cm.StateID 
													 WHERE CityName = @CityName and sm.CountryID = @CountryID
						END
						
						IF (@CityID <= 0)
						BEGIN
							SET @CityID = NULL
						END
						
						------------------------Added by kunal------------------------
						IF @ZIPCode IS NULL OR @ZIPCode=''
						BEGIN
						  SET @zipcodeid=0
						  SET @AddressID=(SELECT Top 1 Addressid FROM AddressMaster WITH(NOLOCK) WHERE ZIPCodeID=0)
						EXEC dbo.usp_IU_AddressMaster_SP
                         -- @Address1 = @Address1,
                          --@Address2 = @Address2,
                          @ZIPCode = @ZIPCode,
						  @ZIPCodeID = 0,
                          @AddressID = @AddressID,
						  --@CompanyID = @CompanyID,
						  @CountryID = @CountryID,
						  @CityID = 0,
                          @ID = @ID OUTPUT; 
						  
						  IF(@AddressID <> 0 AND @AddressID IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.CandidateContactTxn WITH (NOLOCK) WHERE CandidateID = @CandidateID))
                                BEGIN
                                    INSERT INTO [dbo].[CandidateContactTxn]
                                        ([AddressID], [CandidateID])
                                        VALUES(@AddressID, @CandidateID);
                                END
                                ELSE IF @ID <> 0 AND @ID IS NOT NULL
                                BEGIN
                                    UPDATE [dbo].[CandidateContactTxn] SET
                                        [AddressID] = @AddressID
                                    WHERE CandidateID = @CandidateID;
                                END
						END
						-------------------------------------------------------------------------
						IF(@ZIPCodeID > 0 OR (@CountryID IS NOT NULL AND @CountryID > 0)) 
							BEGIN		
								IF NOT EXISTS (SELECT 1 FROM CandidateContactTxn WITH (NOLOCK) 
									WHERE CandidateID = @CandidateID)
 									BEGIN
										INSERT INTO [dbo].[AddressMaster](Address1,Address2,ZIPCodeID,CompanyID)--,CountryID,CityID)
											VALUES ( RTRIM(LTRIM(@Address1)),RTRIM(LTRIM(@Address2)),@ZIPCodeID,1)--,@CountryID,@CityID) 

										SET @AddressID=IDENT_CURRENT('AddressMaster') 
										IF @AddressID > 0 
											BEGIN
												INSERT INTO  CandidateContactTxn(AddressID,CandidateID,CompanyID )
												VALUES(@AddressID,@CandidateID,1 )
											END 
										END
								ELSE
									BEGIN
										UPDATE [dbo].[AddressMaster] 
											SET Address1 = RTRIM(LTRIM(@Address1)) 
												,Address2 = RTRIM(LTRIM(@Address2)) 
												,ZIPCodeID = @ZIPCodeID
												,CompanyID=1
												--,CityID = @CityID 
												--,CountryID = @CountryID
											WHERE  AddressID = @AddressID 					
									END
							END
						--ELSE
						--	BEGIN
						--		DELETE FROM CandidateContactTxn WHERE CandidateID =@CandidateID
						--		DELETE FROM AddressMaster WHERE AddressID = @AddressID
						--	END
				
					
					
				--ADD/UPDATE/DEL CANDIDATEPORTAL
				--IF (@PortalNameID <> 0 AND @PortalNameID IS NOT NULL)
				--		--INSERT
				--	BEGIN
						IF NOT EXISTS (SELECT 1 FROM CandidatePortal WITH (NOLOCK)
								WHERE CandidateID = @CandidateID)
							BEGIN
								INSERT INTO [DBO].[CandidatePortal] (
									PortalNameID
									,PortalName
									,PortalResumeID 
									,CandidateID
									,CreatedBy
									,CompanyID
									)
								VALUES (
									@PortalNameID
									,@portalName
									,@PortalResumeID
									,@CandidateID
									,@CreatedOrModifiedBy
									,@CompanyID
									)
							END
				--		--update
				--		ELSE
				--			BEGIN
				--				UPDATE [DBO].[CandidatePortal]
				--					SET PortalNameID = @PortalNameID
				--						,PortalResumeID = @PortalResumeID 
				--						,CompanyID=@CompanyID
				--					WHERE CandidateID = @CandidateID
				--			END						
				--	END
				--ELSE
				--	BEGIN
				--		DELETE [DBO].[CandidatePortal]
				--			WHERE CandidateID = @CandidateID
				--	END

				--add/update CandidateResume
				IF NOT EXISTS (SELECT 1 FROM CandidateResume WITH (NOLOCK)
						WHERE CandidateID = @CandidateID
						)
					BEGIN
						--insert
						INSERT INTO [dbo].CandidateResume (
							ResumeLabel
							,ResumeContent
							,CreatedDate
							,CandidateID
							,CompanyID
							)
						VALUES (
							RTRIM(LTRIM(@ResumeLabel))
							,@ResumeContent
							,@ResumeCreatedDate
							,@CandidateID
							,1
							)
					END
				ELSE
					BEGIN
						UPDATE [dbo].CandidateResume
							SET ResumeLabel = RTRIM(LTRIM(@ResumeLabel))
							,ResumeContent = @ResumeContent
							,CreatedDate = @ResumeCreatedDate
							,CompanyID=1
						WHERE CandidateID = @CandidateID
					END

				--add/update dispaly CandidateResume
				IF NOT EXISTS ( SELECT 1 FROM DisplayCandidateResume WITH (NOLOCK)
							WHERE CandidateID = @CandidateID
						)
					BEGIN
						--insert
						INSERT INTO [dbo].DisplayCandidateResume (
							HTMLResumeContent
							,CandidateID
							,CompanyID
							)
						VALUES (
							@HTMLResumeContent
							,@CandidateID
							,@CompanyID
							)
					END
						--UPDATE
				--ELSE
				--	BEGIN
				--		UPDATE [dbo].DisplayCandidateResume
				--			SET HTMLResumeContent = @HTMLResumeContent
				--			,CompanyID=@CompanyID
				--		WHERE CandidateID = @CandidateID
				--	END

				--EXEC [dbo].[Beta_usp_IU_CandidateVisa] 
				-- @VisaIDInt
				--,@VisaExpiryDate
				--,@VisaNote
				--,@CandidateID
				--,@CompanyID
				IF(@CandidateID<>0 AND @VisaID IS NOT NULL)
					BEGIN
						DECLARE @VID INT=0
						SELECT TOP 1 @VID=VisaID FROM VisaMaster WITH(NOLOCK) WHERE VisaName=@VisaID 
						IF(@VID>0)
							BEGIN
								IF(NOT EXISTS(SELECT 1 FROM [CandidateVisa] WITH(NOLOCK) WHERE CandidateID = @CandidateID))
									BEGIN
										INSERT INTO [dbo].[CandidateVisa](VisaID,VisaExpiryDate,CandidateID,CompanyID)  
										VALUES (@VID,@VisaExpiryDate,@CandidateID,@CompanyID) 				
									END
								ELSE
									BEGIN
										UPDATE  [dbo].[CandidateVisa] 
											SET 
											VisaID=@VID
											,VisaExpiryDate=@VisaExpiryDate
											,CompanyID=@CompanyID
											WHERE CandidateID=@CandidateID
									END
							END
					END

							
			--add/update JobSearchPriority
			--EXEC [dbo].[usp_IU_JobSearchPriority] @JobSearchPriorityID,@CandidateID

			--add/update JobTypeTypes
			--EXEC @ID = [dbo].[usp_Candidate_JobTypeTypes] @CandidateID,@JobTypeIDs

			----add/update CandidateSalary
			--EXEC @ID = [dbo].[Beta_usp_IU_CandidateSalary] @MinSalary
			--	,@MaxSalary
			--	,@IsNegotiable
			--	,@PayRateTypeID
			--	,@CandidateID
			--	,@CompanyID

			IF(@PayRateTypeID!=0)OR (@IsNegotiable=1)		
		BEGIN
			IF(NOT EXISTS(SELECT 1 FROM [CandidateSalary] WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				BEGIN
					INSERT INTO [dbo].[CandidateSalary]
						( 
						MinSalary
						,MaxSalary
						,IsNegotiable
						,PayRateTypeID
						,CandidateID
						,CompanyID
						)  
					VALUES 
						(        
						 @MinSalary
						,@MaxSalary
						,@IsNegotiable
						,@PayRateTypeID
						,@CandidateID
						,1
						) 
				END
			ELSE
				BEGIN
					UPDATE  [dbo].[CandidateSalary] 
					 SET 
						 MinSalary=@MinSalary
						,MaxSalary=@MaxSalary
						,IsNegotiable=@IsNegotiable
						,PayRateTypeID=@PayRateTypeID
						,CompanyID=1
					 WHERE CandidateID=@CandidateID
				END
		END

			--submitted Resume
				IF (SELECT COUNT(0) FROM @SubmittedResumes)>0
					BEGIN
						INSERT INTO [dbo].[SubmissionResume]
							([CandidateID]
							,[FileName]
							,[FileExtension]
							,[FileType]
							,[FileContent]
							,[CreatedBy]
							,[CreatedDate]
							,[CompanyID])
						SELECT 
							@CandidateID
							,a.FileName
							,a.FileExtension
							,a.FileType
							,a.FileContent
							,@CreatedOrModifiedBy
							,GETDATE()
							,1 
						FROM @SubmittedResumes a
						WHERE (a.ResumeID = 0 OR a.ResumeID IS NULL) AND a.FileContent IS NOT NULL
			 
						UPDATE [dbo].SubmissionResume
							SET [FileName] = a.FileName
								,FileExtension = a.FileExtension
								,FileType  = a.FileType
								,FileContent = a.FileContent
								,ModifiedBy=@CreatedOrModifiedBy
								,ModifiedDate=GETDATE()
						FROM @SubmittedResumes a
							WHERE a.ResumeID <> 0  AND a.ResumeID IS NOT NULL
								AND a.ResumeID = SubmissionResume.ResumeID
								AND a.FileContent IS NOT NULL
					END
			IF (@ResumeID = 0 or @ResumeID is null)
				BEGIN
					SELECT @ResumeID = ResumeID
					FROM CandidateResume  WITH(NOLOCK)
					WHERE CandidateID = @CandidateID
				END

			IF (@ResumeID <> 0 )
				
				BEGIN
------Skills------------------------------------------------------------------

--   DECLARE @count INT =0,
--           @Counter INT =0,
--           @SkillDetailID INT =0,
--     	   @PriorityLevel INT  =0,
--     	   @UserID INT         --= 2600

--IF (SELECT Count(1) FROM @Skills)>0
-- BEGIN
--					SELECT @SkillsID= SkillsID FROM ResumeSkills WITH (NOLOCK) WHERE ResumeID=@ResumeID
--					IF(@SkillsID=0)
--						BEGIN
--							INSERT INTO [dbo].[ResumeSkills](ResumeID,CompanyID )  
--								VALUES (@ResumeID,@CompanyID ) 
--							SET  @SkillsID=IDENT_CURRENT('ResumeSkills')							
--						END

--	IF Exists (Select 1 from @Skills  WHERE (SkillDetailID <> 0 OR SkillDetailID IS NOT NULL)  AND (SkillID IS NOT NULL OR SkillID<>0) )
--	   BEGIN		
					                	 
--					UPDATE [dbo].SkillDetail
--						SET SkillID = a.SkillID
--							,[SkillLevelID] = a.SkillLevelID
--							,[LastUsed]  = a.LastUsed
--							,[YearsUsed] = a.YearsUsed
--					FROM @Skills a
--						WHERE a.SkillDetailID <> 0  AND a.SkillDetailID IS NOT NULL
--							AND a.SkillDetailID = SkillDetail.SkillDetailID
--							AND (a.SkillID IS NOT NULL OR a.SkillID<>0)


--    --      IF OBJECT_ID(N'tempdb..#TempSkillDetails') IS NOT NULL
--    --          DROP TABLE #TempSkillDetails 
--    --                   CREATE TABLE #TempSkillDetails 
--    --                   (
--    --                   ID INT IDENTITY (1,1),
--    --                   [SkillDetailID] [int] NULL,
--	   --                [SkillID] [int] NULL,
--	   --                [SkillLevelID] [int] NULL,
--	   --                [LastUsed] [int] NULL,
--	   --                [YearsUsed] [numeric](5, 2) NULL
--    --                   )

--    --      INSERT INTO  #TempSkillDetails
--    --      SELECT * FROM @Skills WHERE SkillDetailID <> 0  AND SkillDetailID IS NOT NULL
--				--			AND SkillDetailID In (SELECT SkillDetailID from SkillDetail where SkillDetailID In (select SkillDetailID from @Skills))
--				--			AND (SkillID IS NOT NULL OR SkillID<>0)

--    --   SET @count =(select count(*) from  #TempSkillDetails)
--    --   SET @Counter=1

--    --WHILE ( @Counter <=@count )
--    --       BEGIN
--    --                  SELECT @SkillDetailID=[SkillDetailID]
--    --                     FROM #TempSkillDetails
--    --                      WHERE ID=@Counter
                      
--    --     			SET @PriorityLevel =(SELECT Max (PriorityLevel)+ 1 FROM SkillDetailPriorityLevel WITH (NOLOCK) 
--    --     					WHERE SkillDetailID in (SELECT SkillDetailID FROM SkillDetail WITH (NOLOCK) WHERE  SkillsID=@SkillsID))

--    --     				IF(@SkillDetailID <> 0)
--    --     				BEGIN
--    --     					EXEC USP_AI_IU_SkillDetailPriorityLevel @SkillDetailID, @PriorityLevel, @UserID
--    --     				END
--    --     SET @Counter=@Counter+1
         
--    --     END

--END 
--   IF Exists (Select 1 from @Skills  WHERE (SkillDetailID = 0 OR SkillDetailID IS NULL)
--							                 AND (SkillID IS NOT NULL OR SkillID<>0)
--							                AND SkillID NOT IN(SELECT SkillID from SkillDetail WHERE SkillsID=@SkillsID) )
--       BEGIN 

--           DECLARE @OldSkillDetail INT =(SELECT top 1 SkillDetailID FROM [SkillDetail] order by 1 desc)

--				INSERT INTO [dbo].[SkillDetail]
--						   ([SkillID]
--						   ,[SkillLevelID]
--						   ,[LastUsed]
--						   ,[YearsUsed]
--						   ,[SkillsID]
--						   ,[CompanyID])
--					SELECT a.SkillID
--							,a.SkillLevelID
--							,a.LastUsed
--							,a.YearsUsed
--							,@SkillsID
--							,@CompanyID
--					FROM @Skills a
--						WHERE (a.SkillDetailID = 0 OR a.SkillDetailID IS NULL)
--							AND (a.SkillID IS NOT NULL OR a.SkillID<>0)
--							AND a.SkillID NOT IN(SELECT SkillID from SkillDetail WHERE SkillsID=@SkillsID)

--           DECLARE @NewSkillDetail INT =0

--           SET  @NewSkillDetail=IDENT_CURRENT('SkillDetail')


--               IF OBJECT_ID(N'tempdb..#TempSkillDetail') IS NOT NULL
--                   DROP TABLE #TempSkillDetail 
--                            CREATE TABLE #TempSkillDetail 
--                            (
--                            ID INT IDENTITY (1,1),
--                            [SkillDetailID] [int] NULL,
--           	             [SkillID] [int] NULL,
--           	             [SkillLevelID] [int] NULL,
--           	             [LastUsed] [int] NULL,
--           	             [YearsUsed] [numeric](5, 2) NULL
--                            )
           
--           				 INSERT INTO #TempSkillDetail
--           				 SELECT SkillDetailID
--						         ,SkillID
--           					    ,SkillLevelID
--           					    ,LastUsed
--           					    ,YearsUsed
--           					FROM SkillDetail WHERE SkillDetailID BETWEEN @OldSkillDetail AND @NewSkillDetail
           
--				  SET @count= (select count(*) from  #TempSkillDetail)
--				  SET @Counter=1


--           WHILE ( @Counter <=@count )
--                      BEGIN                    
--                                 SELECT @SkillDetailID=[SkillDetailID]
--                                    FROM #TempSkillDetail
--                                     WHERE ID=@Counter
                                 
--                    			SET @PriorityLevel =( SELECT Max (PriorityLevel)+ 1 FROM SkillDetailPriorityLevel WITH (NOLOCK) 
--                    					WHERE SkillDetailID in (SELECT SkillDetailID FROM SkillDetail WITH (NOLOCK) WHERE  SkillsID=@SkillsID))

--								IF @PriorityLevel IS NULL 
--										BEGIN 
--										SET @PriorityLevel =1
--										END 
                             
--                    				IF(@SkillDetailID <> 0)
--                    				BEGIN
--                    					EXEC USP_AI_IU_SkillDetailPriorityLevel @SkillDetailID, @PriorityLevel, @UserID
--                    				END

--                    SET @Counter=@Counter+1   
	    
--         END
--END
--END


					--End of Skill

					--add/update ResumeEducation
					--EXEC [dbo].usp_IU_ResumeEducation @DegreeName
					--	,@InstitutionName
					--	,@EducationDetails
					--	,@PassingYear
					--	--,@CandidateEducationID
					--	,@ResumeID
					--	,0
					--	,NULL
					--	,NULL
					--	,NULL
					--	,NULL
					--	,NULL
					--	,NULL
					--	,NULL

					--add/update ResumeExperience
					IF (NOT EXISTS(SELECT 1 FROM ResumeExperiences WITH(NOLOCK) WHERE ResumeID = @ResumeID))
					--insert
						BEGIN
							INSERT INTO [dbo].ResumeExperiences ([ResumeID],CompanyID)
							VALUES (@ResumeID,1)
							SET @ExperiencesID = IDENT_CURRENT('ResumeExperiences') 
						END
					IF(@ExperiencesID IS NULL OR @ExperiencesID=0)
						BEGIN
							SELECT @ExperiencesID=ExperiencesID FROM ResumeExperiences WITH(NOLOCK)
								WHERE ResumeID=@ResumeID

						END
					--EXEC  dbo.usp_IU_ExperienceDetail @TotalYears
					--	,@USExperience
					--	,@ExperienceNotes
					--	,@ExperiencesID
					--	,@ExperienceDetailID
					--	--,@CompanyID
					--	,@ExperienceDetailID OUTPUT
				END
			
			--EXEC @ID = dbo.Beta_usp_IU_Candidate_ExperienceJobTitle @JobTitleID
			--	,@JobTitleText
			--	,@ExperienceJobTitleID
			--	,@ExperienceDetailID
			--	,@CompanyID

			IF(@JobTitleID=0)
		BEGIN
			SELECT @JobTitleID=JobTitleID FROM JobTitleMaster WITH(NOLOCK) WHERE JobTitleText=@JobTitleText
		END

		IF(@ExperienceDetailID > 0)
		BEGIN
			IF(@JobTitleID > 0)		
				BEGIN
					IF NOT EXISTS(select 1 from ExperienceJobTitle WITH(NOLOCK) where ExperienceDetailID=@ExperienceDetailID)
						BEGIN
							INSERT INTO [dbo].[ExperienceJobTitle]
								(JobTitleID
								,ExperienceDetailID
								,CompanyID     
								)  
							VALUES 
								(@JobTitleID
								,@ExperienceDetailID
								,1
								) 
							SET @ID = IDENT_CURRENT('ExperienceJobTitle')
						END
					ELSE
						BEGIN						
							UPDATE  [dbo].[ExperienceJobTitle] 
								SET JobTitleID=@JobTitleID
									,ExperienceDetailID=@ExperienceDetailID   
									,CompanyID=1        
								WHERE ExperienceJobTitleID=@ExperienceJobTitleID	
							SET  @ID=@ExperienceJobTitleID
						END
				 END
				END


			END
			--Update AppConfig When Candidate Is Totally Parsed  -- Added By Sweta 
			--DECLARE @CandidateParsed INT=0
			
			--SET @CandidateParsed=(SELECT TOP 1 CAST(KeyValue AS INT) FROM AppConfig WITH(NOLOCK) WHERE KeyText='RchilliParse.PastCandiates.CandidateProcessed' AND CompanyID=@CompanyID	)
			
			--UPDATE AppConfig SET Keyvalue=@CandidateParsed+1
			-- WHERE KeyText='RchilliParse.PastCandiates.CandidateProcessed'AND CompanyID=@CompanyID

		--SELECT @CandidateID as CandidateID,@CandidateExistID as CandidateExistID
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

