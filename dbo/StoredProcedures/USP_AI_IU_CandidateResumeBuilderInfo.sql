CREATE PROCEDURE [USP_AI_IU_CandidateResumeBuilderInfo]
-- =============================================
--		Author : Sunil Jadhav
-- Create date : 26-08-2024
-- Description : Insert/update Candidate Resume Builder Info
-- =============================================

--Declare
	@CandidateID INT = 0
	,@Prefix VARCHAR(10) = NULL
	,@FirstName VARCHAR(50) = NULL
	,@MiddleName VARCHAR(30) = NULL
	,@LastName VARCHAR(50) = NULL
	,@SSN VARCHAR(250) = NULL
	,@Birthdate DATETIME = NULL
	,@Email VARCHAR(255) = NULL
	,@VerifiedByEmail BIT = 0
	,@AdditionalInfo VARCHAR(max) = NULL
	,@ProfileUpdatedOn DATETIME = NULL
	,@Password NVARCHAR(100) = NULL
	--CandidatePhone
	,@Home VARCHAR(15) = NULL
	,@Mobile VARCHAR(15) = NULL
	,@Work VARCHAR(15) = NULL
	,@Extension VARCHAR(10) = NULL
	,@Fax VARCHAR(15) = NULL
	,@OtherPhone VARCHAR(15) = NULL
	,@CreatedOrModifiedBy INT = 0
	,@MarriageStatusTypeID INT = 0
	--CandidateResume
	,@ResumeID int=0
	,@ResumeLabel VARCHAR(100) = NULL
	,@HTMLResumeContent VARCHAR(max) = NULL
	,@ResumeContent VARCHAR(max) = NULL
	,@CreatedDate DATETIME = NULL
	,@PortalNameID INT=NULL
	,@PortalResumeID VARCHAR(50) = NULL
	--CandidateFlag
	,@FlagIDs VARCHAR(max) = NULL
	,@Comment VARCHAR(MAX) = NULL
	
	--CandidateAdress
	,@Address1 VARCHAR(200) = NULL
	,@Address2 VARCHAR(200) = NULL
	,@ZIPCode NVARCHAR(15) = NULL
	,@ZIPCodeID INT = 0
	,@AddressID INT = 0
	,@IsRAR BIT = 0
	,@CountryID INT = 1
	,@CompanyID INT = 1
	,@AdditionalEmails	VARCHAR(1300) = NULL

	--Education Information	
	,@DegreeName VARCHAR(255) = NULL
	,@InstitutionName VARCHAR(255) = NULL
	,@PassingYear INT = NULL
	,@EducationDetails VARCHAR(max) = NULL
	,@DegreeType VARCHAR (255) = NULL
	,@IsGraduate   BIT         = 0
    ,@Major VARCHAR (50)       = NULL
    ,@Minor VARCHAR (50)       = NULL
    ,@Location VARCHAR (200)   = NULL
    ,@StartDate DAteTime       = NULL
    ,@Grade NVARCHAR (200)     = NULL
	,@InstituteZIPCode   VARCHAR (15)       = NULL

--Professional Information
	,@ExperiencesID INT = 0
    ,@Time_Period varchar(50)=NULL
    ,@JobTitle  varchar(150)=NULL
    ,@Organization varchar(500)=NULL
    ,@ExperiencesLocation varchar(250)=NULL
    ,@YearsOfExperience decimal(5,2)=NULL
    ,@ExperiencesSkillsID VARCHAR (MAX)=NULL
    ,@ExperienceType varchar (50)=NULL

    ,@AverageStay INT=0
    ,@Achievements varchar(2000)=NULL
    ,@GapPeriod varchar(250)=NULL
    ,@LinkedInProfile varchar(250)=NULL
    ,@Certificates varchar(max)=NULL
    ,@CreatedBy INT=0
    ,@TotalYears Numeric(5,2)=NULL
    ,@USExperience Numeric(5,2)=NULL
    ,@Notes VARCHAR(max)=NULL
    ,@ExperienceDetailID int=0

	
	---Skills ----
	,@SkillsID INT = 0
	,@Skills CandidateSkillsType READONLY

	AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

		DECLARE @ID INT = 0

		--add/update CandidateMaster
		EXEC dbo.Beta_USP_AI_IU_CandidateMaster 
			@CandidateID
			,@Prefix
			,@FirstName
			,@MiddleName
			,@LastName
			,@SSN
			,@Birthdate
			,@Email	
			,NULL		
			,@VerifiedByEmail
			,@AdditionalInfo			
			,@ProfileUpdatedOn
			,@Password
			,@Home
			,@Mobile
			,@Work
			,@Extension
			,@Fax
			,@OtherPhone 
			,@CreatedOrModifiedBy
			,@IsRAR
			,@CountryID
			,@ID OUTPUT
			select @ID

		SET @CandidateID = @ID

		IF (@CandidateID <> 0)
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
				--INSERT INTO @tblEmail
				--SELECT * FROM Split(@AdditionalEmails, ',') 
			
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
				IF @PortalNameID<>18 -- PSI PORTAL ID 
					BEGIN						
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
											SET Address1 = ISNULL( RTRIM(LTRIM(@Address1)),Address1  )
												,Address2 = ISNULL(RTRIM(LTRIM(@Address2)),Address2 )
												,ZIPCodeID = ISNULL(@ZIPCodeID,ZIPCodeID )
												,CompanyID=@CompanyID
											WHERE  AddressID = @AddressID 					
									END
							END
						ELSE
							BEGIN
								DELETE FROM CandidateContactTxn WHERE CandidateID =@CandidateID
								DELETE FROM AddressMaster WHERE AddressID = @AddressID
							END
				
					END
				ELSE
					BEGIN
						DELETE FROM CandidateContactTxn 
							WHERE CandidateID = @CandidateID AND AddressID = @AddressID
						DELETE FROM AddressMaster 
							WHERE AddressID = @AddressID
					END
				
				--add/update CandidateResume
				IF  EXISTS (SELECT 1 FROM CandidateResume WITH (NOLOCK)WHERE CandidateID = @CandidateID)					
					BEGIN
						UPDATE [dbo].CandidateResume
							SET ResumeLabel = RTRIM(LTRIM(@ResumeLabel))
							,ResumeContent = @ResumeContent
							,CreatedDate = NULL
							,CompanyID=@CompanyID
						WHERE CandidateID = @CandidateID
					END
					ELSE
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
							,GETDATE()
							,@CandidateID
							,@CompanyID
							)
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

				
				--Additional Emails
				EXEC [usp_IU_CandidateAdditionalEmail] @CandidateID = @CandidateID, @Emails = @AdditionalEmails
				--ADD/UPDATE/DEL CANDIDATEPORTAL
			IF (@PortalNameID <> 0 OR @PortalNameID IS NOT NULL)
    -- INSERT
    BEGIN
        IF EXISTS (SELECT 1 FROM CandidatePortal WITH (NOLOCK)WHERE CandidateID = @CandidateID)
        BEGIN
            UPDATE [DBO].[CandidatePortal]
                SET PortalNameID = @PortalNameID
                    ,PortalResumeID = @PortalResumeID 
                    ,CompanyID = @CompanyID
                WHERE CandidateID = @CandidateID
        END
  ELSE
		  BEGIN
            INSERT INTO [DBO].[CandidatePortal] (
                 PortalName
                ,PortalNameID
                ,PortalResumeID 
                ,CandidateID
                ,CreatedBy
                ,CreatedDate
                ,CompanyID
                ,DateOfReferral
                ,ProfileUrl
                ,WorkSpaceID
                ,LinkID
            )
            VALUES (
                'ResumeBuilder'
                ,@PortalNameID
                ,@PortalResumeID
                ,@CandidateID
                ,@CreatedOrModifiedBy
                ,GETDATE()
                ,@CompanyID
                ,NULL
                ,NULL
                ,NULL
                ,NULL
            )
        END
        -- UPDATE
        
    END
ELSE
    BEGIN
        DELETE FROM [DBO].[CandidatePortal]
            WHERE CandidateID = @CandidateID
    END

			END

			IF (@ResumeID = 0 or @ResumeID is null)
				BEGIN
					SELECT @ResumeID = ResumeID
					FROM CandidateResume  WITH(NOLOCK)
					WHERE CandidateID = @CandidateID
				END

			IF (@ResumeID <> 0)
				BEGIN
	------Skills------------------------------------------------------------------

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

          END   

   IF  Exists (Select 1 from @Skills  WHERE (SkillDetailID = 0 OR SkillDetailID IS NULL) AND (SkillID IS NOT NULL OR SkillID >0 ) )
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
							AND a.SkillID  NOT IN(SELECT SkillID from SkillDetail WHERE SkillsID=@SkillsID)


           DECLARE @NewSkillDetail INT =0

           SET  @NewSkillDetail=IDENT_CURRENT('SkillDetail')



      
               IF OBJECT_ID(N'tempdb..#TempSkillDetail') IS NOT NULL
			      BEGIN
                   DROP TABLE #TempSkillDetail
				  END  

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

  --add/update ResumeEducation
	DECLARE @InstituteZIPCodeID INT=NULL
	IF(@InstituteZIPCode IS NOT NULL AND @InstituteZIPCode <>'')
		BEGIN
			SELECT @InstituteZIPCodeID=ZIPCodeID FROM  ZIPCodeMaster WITH(NOLOCK) WHERE ZIPCode=@InstituteZIPCode
		END		
	IF(@ResumeID<>0)
		BEGIN
			IF(((@DegreeName IS NOT NULL OR @DegreeName!='')
				OR (@EducationDetails IS NOT NULL OR @EducationDetails!='')				
				 )
				AND NOT EXISTS(SELECT 1 FROM [ResumeEducation] WITH(NOLOCK) WHERE ResumeID = @ResumeID))
			--insert						
				BEGIN
					INSERT INTO [dbo].[ResumeEducation]
						( 
						DegreeName
						,InstitutionName
						,EducationDetails
						,PassingYear
						,IsGraduate
						,Major
						,Minor
						,ResumeID
						,Address1
						,ZIPCodeID
						,StartDate
						,CompanyID 
						,Grade
						)  
					VALUES 
						(            
						@DegreeName
						,@InstitutionName
						,@EducationDetails
						,@PassingYear
						,@IsGraduate
						,@Major
						,@Minor
						,@ResumeID
						,@Location
						,@InstituteZIPCodeID
						,@StartDate
						,@CompanyID 
						,@Grade
						) 
				END
			--update
			ELSE
					   BEGIN
						  UPDATE  [dbo].[ResumeEducation] 
							   SET DegreeName=@DegreeName
								   ,InstitutionName=@InstitutionName
								   ,EducationDetails=@EducationDetails
								   ,PassingYear=@PassingYear
								   ,IsGraduate=@IsGraduate
								   ,Major=@Major
								   ,Minor=@Minor
								   ,Address1=@Location
								   ,ZIPCodeID=@InstituteZIPCodeID
							   WHERE ResumeID = @ResumeID	

					   END
				END  
		END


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
				 IF @ExperiencesID >0
				 BEGIN
                         Exec [dbo].[Usp_AI_I_CandidateExperience]
						             @CandidateID =@CandidateID,
                                     @Time_Period =@Time_Period,
                                     @JobTitle  =@JobTitle,
                                     @Organization =@Organization,
                                     @Location =@ExperiencesLocation,
                                     @YearsOfExperience =@YearsOfExperience,
                                     @SkillsID =@ExperiencesSkillsID,
                                     @ExperienceType =@ExperienceType
                END  

 IF @CandidateID >0 
      BEGIN
              EXEC [dbo].[usp_AI_IU_CandidateProfessionalExperienceDetails]
                              @CandidateID  = @CandidateID,
                              @ResumeID  = @ResumeID,
                              @AverageStay =@AverageStay,
                              @Achievements =@Achievements,
                              @GapPeriod =@GapPeriod,
                              @LinkedInProfile =@LinkedInProfile,
                              @Certificates =@Certificates,
                              @CreatedBy =@CreatedBy,
                              @CompanyID =@CompanyID,
                              @TotalYears =@TotalYears,
                              @USExperience =@USExperience,
                              @Notes =@Notes,
                              @ExperienceDetailID =@ExperienceDetailID

       END

 
		SELECT @CandidateID

	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

