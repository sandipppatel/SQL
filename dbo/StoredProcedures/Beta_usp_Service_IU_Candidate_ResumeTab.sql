CREATE PROCEDURE [Beta_usp_Service_IU_Candidate_ResumeTab]
-- =============================================
--		Author : Haresh Kyada
-- Create date : 21-10-2017
-- Description : Insert/update Candidate ResumeInfo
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
	,@VisaID INT = 0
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
	,@CompanyID TINYINT=NULL
	,@SkillsID INT = 0
	,@Skills CandidateSkillsType READONLY
	,@SubmittedResumes CandidateSubmittedResumeType READONLY	
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

		DECLARE @ID INT = 0
		DECLARE @CandidateExistID INT = 0 
		Select top 1 @CandidateExistID=CandidateID from CandidateMaster cand With (Nolock) where 		
		(Email =CASE WHEN @Email<>'' AND @Email IS NOT NULL THEN @Email END
		OR
		Mobile=CASE WHEN @Mobile<>'' AND @Mobile IS NOT NULL THEN @Mobile END
		OR 
		Home = CASE WHEN @Mobile<>'' AND @Mobile IS NOT NULL THEN @Mobile END					
		)
		and
		CandidateID<>@CandidateID
		IF(@CandidateExistID=0)
				BEGIN
					EXEC dbo.Beta_usp_IU_CandidateMaster 
						@CandidateID
						,@Prefix
						,@FirstName
						,@MiddleName
						,@LastName
						,@SSN
						,@Birthdate
						,@Email			
						,@VerifiedByEmail
						,@AdditionalInfo			
						,@ProfileUpdatedOn
						,@Password
						,@Home
						,@Mobile
						,@Work
						,@WorkExt
						,@CreatedOrModifiedBy
						,@IsRARTSC
						,@CompanyID 
						,0
						,1
						,@ID OUTPUT

					SET @CandidateID=@ID
				END
			ELSE
				BEGIN
					SET @CandidateID=@CandidateExistID
					SELECT @CandidateID as CandidateID,@CandidateExistID as CandidateExistID 
				END		
		
		SELECT @CandidateID as CandidateID,@CandidateExistID as CandidateExistID 
		
		IF (@CandidateID>0)
			BEGIN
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
				ELSE
					BEGIN
						DELETE [DBO].[CandidateNotes]
							WHERE CandidateID = @CandidateID
					END
				--insert/update CandidateAdditionalEmail
				DECLARE @tblEmail TABLE(rowId INT,Email varchar(255))
				INSERT INTO @tblEmail
				SELECT * FROM Split(@AdditionalEmails, ',') 
			
			    DELETE FROM CandidateAdditionalEmail
				WHERE CandidateID= @CandidateID
					AND AdditionalEmail NOT IN (SELECT Email FROM @tblEmail)
				
				DELETE FROM @tblEmail
				WHERE Email in(SELECT AdditionalEmail FROM CandidateAdditionalEmail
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
											
						IF(@ZIPCodeID > 0) 
							BEGIN		
								IF NOT EXISTS (SELECT 1 FROM CandidateContactTxn WITH (NOLOCK) 
									WHERE CandidateID = @CandidateID)
 									BEGIN
										INSERT INTO [dbo].[AddressMaster](Address1,Address2,ZIPCodeID,CompanyID)
											VALUES ( RTRIM(LTRIM(@Address1)),RTRIM(LTRIM(@Address2)),@ZIPCodeID,@CompanyID) 

										SET @AddressID=IDENT_CURRENT('AddressMaster') 
										IF @AddressID > 0 
											BEGIN
												INSERT INTO  CandidateContactTxn(AddressID,CandidateID,CompanyID )
												VALUES(@AddressID,@CandidateID,@CompanyID )
											END 
										END
								ELSE
									BEGIN
										UPDATE [dbo].[AddressMaster] 
											SET Address1 = RTRIM(LTRIM(@Address1)) 
												,Address2 = RTRIM(LTRIM(@Address2)) 
												,ZIPCodeID = @ZIPCodeID
												,CompanyID=@CompanyID
											WHERE  AddressID = @AddressID 					
									END
							END
						ELSE
							BEGIN
								DELETE FROM CandidateContactTxn WHERE CandidateID =@CandidateID
								DELETE FROM AddressMaster WHERE AddressID = @AddressID
							END
				
					
					
				--ADD/UPDATE/DEL CANDIDATEPORTAL
				IF (@PortalNameID <> 0 AND @PortalNameID IS NOT NULL)
						--INSERT
					BEGIN
						IF NOT EXISTS (SELECT 1 FROM CandidatePortal WITH (NOLOCK)
								WHERE CandidateID = @CandidateID)
							BEGIN
								INSERT INTO [DBO].[CandidatePortal] (
									PortalNameID
									,PortalResumeID 
									,CandidateID
									,CreatedBy
									,CompanyID
									)
								VALUES (
									@PortalNameID
									,@PortalResumeID
									,@CandidateID
									,@CreatedOrModifiedBy
									,@CompanyID
									)
							END
						--update
						ELSE
							BEGIN
								UPDATE [DBO].[CandidatePortal]
									SET PortalNameID = @PortalNameID
										,PortalResumeID = @PortalResumeID 
										,CompanyID=@CompanyID
									WHERE CandidateID = @CandidateID
							END						
					END
				ELSE
					BEGIN
						DELETE [DBO].[CandidatePortal]
							WHERE CandidateID = @CandidateID
					END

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
							,@CompanyID
							)
					END
				ELSE
					BEGIN
						UPDATE [dbo].CandidateResume
							SET ResumeLabel = RTRIM(LTRIM(@ResumeLabel))
							,ResumeContent = @ResumeContent
							,CreatedDate = @ResumeCreatedDate
							,CompanyID=@CompanyID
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
				ELSE
					BEGIN
						UPDATE [dbo].DisplayCandidateResume
							SET HTMLResumeContent = @HTMLResumeContent
							,CompanyID=@CompanyID
						WHERE CandidateID = @CandidateID
					END

				EXEC [dbo].[Beta_usp_IU_CandidateVisa] 
				 @VisaID
				,@VisaExpiryDate
				,@VisaNote
				,@CandidateID
				,@CompanyID
							
			--add/update JobSearchPriority
			EXEC [dbo].[Beta_usp_IU_CandidateJobSearchPriority] @JobSearchPriorityID,@CandidateID,@CompanyID

			--add/update JobTypeTypes
			EXEC @ID = [dbo].[Beta_usp_IU_Candidate_JobTypeTypes] @CandidateID,@JobTypeIDs,@CompanyID

			--add/update CandidateSalary
			EXEC @ID = [dbo].[Beta_usp_IU_CandidateSalary] @MinSalary
				,@MaxSalary
				,@IsNegotiable
				,@PayRateTypeID
				,@CandidateID
				,@CompanyID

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
							,@CompanyID 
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
	--------------Skills------------------------------------

   DECLARE @count INT =0,
           @Counter INT =0,
           @SkillDetailID INT =0,
     	   @PriorityLevel INT  =0,
     	   @UserID INT         = 2600

IF (SELECT Count(1) FROM @Skills)>0
 BEGIN
					SELECT @SkillsID= SkillsID FROM ResumeSkills WITH (NOLOCK) WHERE ResumeID=@ResumeID
					IF(@SkillsID=0)
						BEGIN
							INSERT INTO [dbo].[ResumeSkills](ResumeID,CompanyID )  
								VALUES (@ResumeID,@CompanyID ) 
							SET  @SkillsID=IDENT_CURRENT('ResumeSkills')							
						END

	IF Exists (Select 1 from @Skills  WHERE (SkillDetailID <> 0 OR SkillDetailID IS NOT NULL)  AND (SkillID IS NOT NULL OR SkillID<>0) )
	   BEGIN		
					                	 
					UPDATE [dbo].SkillDetail
						SET SkillID = a.SkillID
							,[SkillLevelID] = a.SkillLevelID
							,[LastUsed]  = a.LastUsed
							,[YearsUsed] = a.YearsUsed
					FROM @Skills a
						WHERE a.SkillDetailID <> 0  AND a.SkillDetailID IS NOT NULL
							AND a.SkillDetailID = SkillDetail.SkillDetailID
							AND (a.SkillID IS NOT NULL OR a.SkillID<>0)


					--	  IF OBJECT_ID(N'tempdb..#TempSkillDetails') IS NOT NULL
					--		  DROP TABLE #TempSkillDetails 
					--				   CREATE TABLE #TempSkillDetails 
					--				   (
					--				   ID INT IDENTITY (1,1),
					--				   [SkillDetailID] [int] NULL,
					--				   [SkillID] [int] NULL,
					--				   [SkillLevelID] [int] NULL,
					--				   [LastUsed] [int] NULL,
					--				   [YearsUsed] [numeric](5, 2) NULL
					--				   )

					--	  INSERT INTO  #TempSkillDetails
					--	  SELECT * FROM @Skills WHERE SkillDetailID <> 0  AND SkillDetailID IS NOT NULL
					--						AND SkillDetailID In (SELECT SkillDetailID from SkillDetail where SkillDetailID In (select SkillDetailID from @Skills))
					--						AND (SkillID IS NOT NULL OR SkillID<>0)

					--   SET @count =(select count(*) from  #TempSkillDetails)
					--   SET @Counter=1

					--WHILE ( @Counter <=@count )
					--	   BEGIN
					--				  SELECT @SkillDetailID=[SkillDetailID]
					--					 FROM #TempSkillDetails
					--					  WHERE ID=@Counter
                      
     --    							SET @PriorityLevel =(SELECT Max (PriorityLevel)+ 1 FROM SkillDetailPriorityLevel WITH (NOLOCK) 
     --    									WHERE SkillDetailID in (SELECT SkillDetailID FROM SkillDetail WITH (NOLOCK) WHERE  SkillsID=@SkillsID))

     --    								IF(@SkillDetailID <> 0)
     --    								BEGIN
     --    									EXEC USP_AI_IU_SkillDetailPriorityLevel @SkillDetailID, @PriorityLevel, @UserID
     --    								END
					--	 SET @Counter=@Counter+1
         
					--	 END

END 
   IF Exists (Select 1 from @Skills  WHERE (SkillDetailID = 0 OR SkillDetailID IS NULL)
							                 AND (SkillID IS NOT NULL OR SkillID<>0)
							                AND SkillID NOT IN(SELECT SkillID from SkillDetail WHERE SkillsID=@SkillsID) )
       BEGIN 

           DECLARE @OldSkillDetail INT =(SELECT top 1 SkillDetailID FROM [SkillDetail] order by 1 desc)

				INSERT INTO [dbo].[SkillDetail]
						   ([SkillID]
						   ,[SkillLevelID]
						   ,[LastUsed]
						   ,[YearsUsed]
						   ,[SkillsID]
						   ,[CompanyID])
					SELECT a.SkillID
							,a.SkillLevelID
							,a.LastUsed
							,a.YearsUsed
							,@SkillsID
							,@CompanyID
					FROM @Skills a
						WHERE (a.SkillDetailID = 0 OR a.SkillDetailID IS NULL)
							AND (a.SkillID IS NOT NULL OR a.SkillID<>0)
							AND a.SkillID NOT IN(SELECT SkillID from SkillDetail WHERE SkillsID=@SkillsID)

           DECLARE @NewSkillDetail INT =0

           SET  @NewSkillDetail=IDENT_CURRENT('SkillDetail')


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
                    					WHERE SkillDetailID in (SELECT SkillDetailID FROM SkillDetail WITH (NOLOCK) WHERE  SkillsID=@SkillsID))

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
END
END
---------------------------END Of Skills ----------------------------------------

					--add/update ResumeEducation
					EXEC [dbo].Beta_usp_IU_ResumeEducation @DegreeName
						,@InstitutionName
						,@EducationDetails
						,@PassingYear
						--,@CandidateEducationID
						,@ResumeID
						,0
						,NULL
						,NULL
						,NULL
						,NULL
						,NULL
						,NULL
						,@CompanyID
						,0

					--add/update ResumeExperience
					IF (NOT EXISTS(SELECT 1 FROM ResumeExperiences WITH(NOLOCK) WHERE ResumeID = @ResumeID))
					--insert
						BEGIN
							INSERT INTO [dbo].ResumeExperiences ([ResumeID],CompanyID)
							VALUES (@ResumeID,@CompanyID)
							SET @ExperiencesID = IDENT_CURRENT('ResumeExperiences') 
						END
					IF(@ExperiencesID IS NULL OR @ExperiencesID=0)
						BEGIN
							SELECT @ExperiencesID=ExperiencesID FROM ResumeExperiences WITH(NOLOCK)
								WHERE ResumeID=@ResumeID

						END
					EXEC  dbo.Beta_usp_IU_Candidate_ExperienceDetail @TotalYears
						,@USExperience
						,@ExperienceNotes
						,@ExperiencesID
						,@ExperienceDetailID
						,@CompanyID
						,@ExperienceDetailID OUTPUT
				END
			
			EXEC @ID = dbo.Beta_usp_IU_Candidate_ExperienceJobTitle @JobTitleID
				,@JobTitleText
				,@ExperienceJobTitleID
				,@ExperienceDetailID
				,@CompanyID
			END
		
		SELECT @CandidateID as CandidateID,@CandidateExistID as CandidateExistID
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

