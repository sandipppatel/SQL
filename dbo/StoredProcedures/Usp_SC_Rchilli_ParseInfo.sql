
CREATE PROCEDURE [Usp_SC_Rchilli_ParseInfo]  
-- =============================================  
-- Author:  Haresh Kyada
-- Create date: 02-March-2024  
-- Description: Insert/update Candidate ResumeInfo  
-- Changes made for Including Provider candidate upload ON 15-Mar-2024 by Aravindhan 
-- =============================================  
@CandidateID            INT           = 0,  
@FirstName              VARCHAR(50)   = NULL,  
@MiddleName             VARCHAR(30)   = NULL,  
@LastName               VARCHAR(50)   = NULL,  
@Birthdate              DATETIME      = NULL,  
@Email                  VARCHAR(255)  = NULL,  
@Mobile                 VARCHAR(15)   = NULL,  
@HTMLResumeContent      VARCHAR(MAX)  = NULL,  
@Address1               VARCHAR(200)  = NULL,
@CityName               VARCHAR(200)  = NULL,
@StateName              VARCHAR(200)  = NULL,
@ZIPCode                VARCHAR(20)  = NULL,  
@CountryName			VARCHAR(200)  = NULL,
@MinSalary                VARCHAR(20)  = NULL,  
@MaxSalary                VARCHAR(20)  = NULL,  
@TotalYears                VARCHAR(20)  = NULL,  
@AverageStay                VARCHAR(20)  = NULL,  
@Achievements                VARCHAR(2000)  = NULL,  
@GapPeriod                VARCHAR(1000)  = NULL,  
@LinkedInProfile                VARCHAR(250)  = NULL,  
@Certificates                VARCHAR(MAX)  = NULL,  
@ResumeSummary               VARCHAR(MAX)  = NULL,  
@ExecutiveSummary VARCHAR(MAX)  = NULL,  	
@ManagementSummary  VARCHAR(MAX)  = NULL,  
@SearchString VARCHAR(1000)=NULL,
@DetailResume VARCHAR(MAX)=NULL,
@Skills TT_SC_CheckListSkillGridType readonly,
@PastEmployment TT_SC_CandidatePastEmploymentType readonly,
@Candidatedetails BETA_RCHILLIDETAILSTYPE READONLY,
@UserID    INT = 0,  
@CompanyID INT = 1,
@FileName VARCHAR(50) = NULL,
@AssignedUserTxn TT_SC_GenericTypeTxn READONLY,
@IsProviderUploaded BIT = 0	
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
             DECLARE @ID INT= 0			
				,@CountryID INT=0
				,@AddressID INT=0
				,@ZIPCodeID INT=0
			SELECT @CountryID=CountryID FROM CountryMaster WITH(NOLOCK) WHERE CountryName=@CountryName

			IF(@CountryID=0)
				BEGIN
					SET @CountryID=NULL
				END

				DECLARE @IsCandidateAlreadyExistsWithProvider BIT = 0;

             --add/update CandidateMaster  
			--IF(@IsProviderUploaded = 1 AND @CandidateID = 0 )
			
			--	BEGIN
			--			Declare @IsVMP BIT = 0;
			--			Declare @IsRestrictedToOrganisation BIT = 0;
			--			Declare @IsDirectContact BIT = 0;
 
			--			SELECT @IsVMP=IsVMP FROM CompanyMaster WHERE CompanyID = @CompanyID
 
			--			IF @IsVMP = 1
			--				BEGIN 
			--					

			--					SET @IsDirectContact = 0
			--				END
			--			ELSE
			--				BEGIN 
			--					SET @IsRestrictedToOrganisation = 0
			--					SET @IsDirectContact = 1
			--				END
			--		IF (@Email IS NOT NULL AND  Exists(SELECT 1 FROM CandidateMaster CM WITH (NOLOCK) WHERE CM.Email = @Email))
			--			BEGIN						
							
			--				EXEC Usp_SC_supportProvider_I_Notification @UserID,70
							
			--				SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH (NOLOCK) WHERE CM.Email = @Email

			--				INSERT INTO [BulkImportFileProcessing]([FilePath],[FileStatus],[DateTime],
			--				 [CandidateID],[Message],[UploadStatus],[CompanyID])
			--				 VALUES(@FileName,'Processed',GETDATE(),@CandidateID,'This candidate already exists in the system','Failed',@CompanyID)
							 
			--			END
			--		ELSE	
			--			BEGIN
						
			--				INSERT INTO CandidateMaster(FirstName,LastName,MiddleName,Mobile,Birthdate,Email,CountryID,CreatedBy,CreatedDate,CompanyID,CandidateSourceMasterID,IsRangamDirectContact) -- createdBy,CompanyID,CandidateSourceMasterID
			--				VALUES(@FirstName,@LastName,@MiddleName,@Mobile,@Birthdate,@Email,@CountryID,@UserID,GETDATE(),@CompanyID,12,@IsDirectContact)
			--				SET @CandidateID = IDENT_CURRENT('CandidateMaster') 


			--				 INSERT INTO  CandidateCompanyMaster(CandidateID,CompanyID,IsActive,StatusID,
			--				 IsProviderEditMyProfile,CreatedDate,IsRestrictedToOrganization)
			--				 VALUES(@CandidateID,@CompanyID,1,2,1,GETDATE(),@IsRestrictedToOrganisation)

			--				 INSERT INTO [BulkImportFileProcessing]([FilePath],[FileStatus],[DateTime],
			--				 [CandidateID],[Message],[UploadStatus],[CompanyID])
			--				 VALUES(@FileName,'Processed',GETDATE(),0,'Processed Successfully','Successful',@CompanyID)	
							 
			--				  INSERT INTO CandidateAssignTxn (CandidateID, CandidateAssignDate, IsCandidateAssignActive, CreatedBy, CreatedDate, CompanyID,UserID)
			--				  SELECT @CandidateID, GETDATE(), 1, @UserID, GETDATE(), @CompanyID,ID FROM @AssignedUserTxn					

			--				EXEC Usp_SC_supportProvider_I_Notification @UserID,69 -- Notification(success) 
							
			--				EXEC Usp_SC_SupportProvider_SendCandidateCreatedEmail @UserID ,@CompanyID ,@CandidateID
							
			--			END
			--	END
			IF(@CandidateID>0 AND @IsCandidateAlreadyExistsWithProvider = 0)
				BEGIN 

				IF(@IsProviderUploaded = 0)
					BEGIN
						UPDATE CandidateMaster SET 
							FirstName=@FirstName
							,LastName=@LastName
							,MiddleName=@MiddleName
							,Mobile=@Mobile
							,Birthdate=@Birthdate
							,CountryID=@CountryID
							,ProfileUpdateDateByCandidate=GETDATE()
							,ModifiedDate=GETDATE()
						WHERE CandidateID=@CandidateID
					END
				
		 
					--Job Seeker address
					SELECT @AddressID=AddressID  FROM CandidateContactTxn WITH (NOLOCK)  WHERE CandidateID = @CandidateID
					IF(@ZIPCodeID = 0)  
						BEGIN  
							SELECT TOP 1 @ZIPCodeID = zipcodeid FROM   zipcodemaster WITH (nolock) WHERE  zipcode = RTRIM(LTRIM(@ZIPCode))   
						END  
  
					IF(@ZIPCodeID > 0 )   
						BEGIN
							IF(@AddressID = 0)   
								BEGIN  
									INSERT INTO [dbo].[AddressMaster]   
											([address1],   
											 [address2],   
											 [zipcodeid],
											 CompanyID)   
										VALUES( RTRIM(LTRIM(@Address1)),   
											NULL,   
											@ZIPCodeID,
											@CompanyID)  
  
									SET @AddressID=IDENT_CURRENT('AddressMaster') 
							
									IF(@AddressID > 0 AND NOT EXISTS(SELECT 1 FROM CandidateContactTxn WITH (NOLOCK) WHERE CandidateID = @CandidateID ))  
											BEGIN  
												INSERT INTO [dbo].[CandidateContactTxn]  
												([AddressID],  
												[CandidateID],
												CompanyID
												)  
												VALUES  
												(@AddressID,  
												@CandidateID,  
												@CompanyID
												);  
											END
								END 
							ELSE
								BEGIN
									UPDATE AddressMaster SET Address1=@Address1,ZIPCodeID=@ZIPCodeID
									WHERE AddressID=@AddressID
								END
          				END
			
					--add/update dispaly CandidateResume  
					IF NOT EXISTS(SELECT 1 FROM DisplayCandidateResume WITH (NOLOCK) WHERE CandidateID = @CandidateID)  
						BEGIN  
							INSERT INTO [dbo].DisplayCandidateResume  
								(HTMLResumeContent,  
								CandidateID,
								CompanyID
								)  
							 VALUES  
								(@HTMLResumeContent,  
								@CandidateID,
								@CompanyID
							 );  
						END 
					ELSE  
						BEGIN  
							UPDATE [dbo].DisplayCandidateResume  
								SET  HTMLResumeContent = @HTMLResumeContent  
							WHERE CandidateID = @CandidateID;  
						END 
					--====================
					IF NOT EXISTS(select 1 from CandidateResume WITH(NOLOCK) WHERE CandidateID=@CandidateID)
						BEGIN
							INSERT INTO CandidateResume(CandidateID,CompanyID,ResumeContent)
							VALUES(@CandidateID,@CompanyID,@DetailResume)
						END
					ELSE IF(@DetailResume IS NOT NULL)
						BEGIN
							UPDATE CandidateResume SET ResumeContent=@DetailResume 
							WHERE CandidateID=@CandidateID
						END

					Declare @ExperiencesID INT=0
						,@CandidateProfessionalExperienceDetailsID INT=0
   
					SELECT @ExperiencesID=RE.ExperiencesID 
					FROM ResumeExperiences RE WITH(NOLOCK)   
					INNER JOIN CandidateResume CR WITH(NOLOCK) 
						ON RE.ResumeID=CR.ResumeID  
					WHERE CR.CandidateID=@CandidateID  
						 
					IF(@ExperiencesID > 0)  
						BEGIN   
							SELECT @CandidateProfessionalExperienceDetailsID=CandidateProfessionalExperienceDetailsID 
							FROM CandidateProfessionalExperienceDetails cpe WITH(NOLOCK) 
							WHERE cpe.ExperiencesID = @ExperiencesID 

							IF(@CandidateProfessionalExperienceDetailsID=0)
								BEGIN  
									INSERT INTO [dbo].[CandidateProfessionalExperienceDetails]  
									   ([AverageStay]  
									   ,[GapPeriod]  
									   ,[Achievements]  
									   ,[LinkedInProfileUrl]  
									   ,[Certification]  
									   ,[ExperiencesID]  
									   ,[CreatedOrModifiedDate]
									   ,[CompanyID])  
									VALUES(@AverageStay,
									   LTRIM(RTRIM(@GapPeriod)),  
									   LTRIM(RTRIM(@Achievements)),  
									   @LinkedInProfile,  
									   LTRIM(RTRIM(@Certificates)),  
									   @ExperiencesID,  
									   GetDATE(),  
									   @CompanyID)  
  
									SET @ID=IDENT_CURRENT('CandidateProfessionalExperienceDetails')  
								END
							ELSE IF(@CandidateProfessionalExperienceDetailsID > 0)  
								BEGIN  
									UPDATE CandidateProfessionalExperienceDetails   
									SET AverageStay=@AverageStay,  
									GapPeriod=@GapPeriod,  
									Achievements=@Achievements,  
									LinkedInProfileUrl=@LinkedInProfile,  
									Certification=@Certificates,  
									CreatedOrModifiedDate=GETDATE()  
									WHERE ExperiencesID=@ExperiencesID  
									AND CandidateProfessionalExperienceDetailsID=@CandidateProfessionalExperienceDetailsID  
								END  
						END      
					--====================
					DECLARE @CandidateProfessionalSummaryDetailsID INT=0
					SELECT @CandidateProfessionalSummaryDetailsID=CandidateProfessionalSummaryDetailsID
					FROM CandidateProfessionalSummaryDetails WITH (NOLOCK) WHERE CandidateID= @CandidateID

					IF(@CandidateProfessionalSummaryDetailsID =0)  
						BEGIN  
							INSERT INTO [dbo].[CandidateProfessionalSummaryDetails]  
								(  
								[ResumeSummary]  
								,[ExecutiveSummary]  
								,[ManagementSummary]  
								,[CandidateID]  
								,[CreatedOrModifiedDate]  
								,[CompanyID])  
							Values  
								(  
								@ResumeSummary,  
								@ExecutiveSummary,  
								@ManagementSummary,  
								@CandidateID,  
								GETDATE(),  
								@CompanyID  
							   ) 
        				END  
     				ELSE  
						BEGIN  
							UPDATE [dbo].[CandidateProfessionalSummaryDetails]  
							SET   
								[ResumeSummary] = @ResumeSummary  
								,[ExecutiveSummary] = @ExecutiveSummary  
								,[ManagementSummary] = @ManagementSummary  
								,[CreatedOrModifiedDate]=GETDATE()  
							WHERE CandidateID=@CandidateID 
						END  
    
					--======================
					--Skill----
					DECLARE @ResumeID INT=0
						,@SkillsID INT=0

					IF (@ResumeID = 0)  
						BEGIN  
							SELECT @ResumeID = ResumeID  
							FROM CandidateResume WITH(NOLOCK)  
							WHERE CandidateID = @CandidateID  
						END  
  
					IF (@ResumeID>0 AND (SELECT Count(1) FROM @Skills)>0)  
						BEGIN  
							SELECT @SkillsID= SkillsID FROM ResumeSkills WITH (NOLOCK) WHERE ResumeID=@ResumeID  
							IF(@SkillsID=0)  
								BEGIN  
									INSERT INTO [dbo].[ResumeSkills](ResumeID,CompanyID )    
									VALUES (@ResumeID,@CompanyID )   
									SET  @SkillsID=IDENT_CURRENT('ResumeSkills')         
								END  
						
							;WITH tmp as (select ROW_NUMBER()Over(partition by s.skillname order by s.skillname asc)rownum, sm.SkillID,sm.SkillName from @Skills s
								INNER JOIN SkillMaster sm on sm.SkillName=s.SkillName
								WHERE sm.SkillID NOT IN(select Skillid from SkillDetail WHERE SkillsID=@SkillsID)
							)

							INSERT INTO [dbo].[SkillDetail]  
								([SkillID]  
								,[SkillLevelID]  
								,[LastUsed]  
								,[YearsUsed]  
								,[SkillsID]  
								,[CompanyID])  
							SELECT SkillID  
							  ,1  
							  ,0  
							  ,0  
							  ,@SkillsID  
							  ,@CompanyID  
							FROM tmp WHERE rownum=1  
						END
         
					---End of Skill

					--past employment				 
					 INSERT INTO [dbo].[CandidatePastEmployment]  
						(   
						 EmployerName  
						 ,StartDate  
						 ,EndDate  
						 ,Comments  
						 ,Location  
						 ,JobTitle  
						 ,IsActive  
						 ,CandidateID  
						 ,PastEmploymentDescription
						 ,CompanyID
						 ,IsCurrentlyWorkingHere
						)    
						SELECT EmployerName
							,StartDate
							,EndDate
							,Comments
							,[Location]
							,JobTitle
							,1
							,@CandidateID
							,CandidatePastEmploymentDescription 
							,@CompanyID
							,IsCurrentlyWorkingHere
						FROM @PastEmployment WHERE EmployerName NOT IN(Select EmployerName FROM [CandidatePastEmployment] WITH(NOLOCK)
						WHERE CandidateID=@CandidateID)
					
					-- end of past employment

					--rchilli detail txn
					---BEGIN TRANSACTION  
					IF OBJECT_ID(N'tempdb..#TempOther') IS NOT NULL  
						BEGIN  
							DROP TABLE #TempOther  
						END  
  
					IF EXISTS (SELECT 1 FROM @Candidatedetails)
						BEGIN
							SELECT * INTO #TempOther  
							FROM @Candidatedetails;  
            
							DECLARE @DetailstypeID INT;  
							DECLARE @DetailsText VARCHAR(MAX);  
      
							IF OBJECT_ID(N'tempdb..#TempOther') IS NOT NULL  
								BEGIN  
									WHILE EXISTS (SELECT * FROM #TempOther)  
										BEGIN  
											SELECT TOP 1 @DetailstypeID = RchilliDetailsTypeID,  
												@DetailsText = RchilliDetailsText  
											FROM #TempOther;  

											IF NOT EXISTS( SELECT 1 FROM CandidateRchilliDetailsTxn WITH(NOLOCK) 
												WHERE RchilliDetailsTypeID = @DetailstypeID  
												AND CandidateID = @CandidateID)  
												BEGIN  
													INSERT INTO [dbo].[CandidateRchilliDetailsTxn]  
														 ([RchilliDetailsText],  
														  [CandidateID],  
														  [RchilliDetailsTypeID],  
														  [UserID],  
														  [CreatedOrModifiedDate],  
														  [CompanyID]  
														 )  
													SELECT RchilliDetailsText,  
														   @CandidateID,  
														   RchilliDetailsTypeID,  
														   @UserID,  
														   GETDATE(),  
														   @CompanyID  
													FROM @Candidatedetails; 
  
													IF OBJECT_ID('tempdb..#Results') IS NOT NULL  
														BEGIN  
															IF EXISTS(SELECT 1 FROM #TempOther WHERE RchilliDetailsTypeID=@DetailstypeID)  
																BEGIN  
																	DELETE FROM #TempOther WHERE RchilliDetailsTypeID=@DetailstypeID;  
																END  
														END  
          										END 
											ELSE  
												BEGIN  
													UPDATE CandidateRchilliDetailsTxn   
													SET RchilliDetailsText=@DetailsText  
													WHERE RchilliDetailsTypeID=@DetailstypeID   
													AND CandidateID=@CandidateID  
  
													DELETE FROM #TempOther WHERE RchilliDetailsTypeID=@DetailstypeID;  
												END  
  
										END  
    
								END
						END
  
					--end of rchilli txn

					--skill keywords
					IF(@SearchString IS NOT NULL)
						BEGIN
							INSERT INTO  CandidateSearchString(SearchString,CandidateID,CreatedDate,CompanyID )  
							VALUES(@SearchString,@CandidateID,GETDATE(),1 )  
						END
				END
         SELECT @CandidateID;  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.uspErrorHandling;  
         END CATCH;  
     END;

GO

