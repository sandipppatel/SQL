CREATE PROCEDURE [Beta_Usp_Career_IU_Register_From_JobFair]
-- =============================================
-- Author : Haresh Kyada
-- Create date : 17-04-2019
-- Description : Insert/update Candidate Registration Info From Job Fair
-- =============================================
	@FirstName VARCHAR(50) = NULL
	,@LastName VARCHAR(50) = NULL
	,@Email VARCHAR(255) = NULL
	,@Mobile VARCHAR(15) = NULL
	,@Address1 VARCHAR(200) = NULL
	,@ZIPCode VARCHAR(20) = NULL
	,@ZIPCodeID INT= NULL
	,@DegreeName VARCHAR(255) = NULL
	,@PassingYear INT = NULL	
	,@IsGraduate Bit = NULL	
	,@Major VARCHAR(500) = NULL	
	,@Minor VARCHAR(500) = NULL	
	,@RegistrationCode VARCHAR(50) = NULL
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

		DECLARE @ID INT = 0
		DECLARE @CandidateID INT=0
		DECLARE @CompanyID TINYINT=1
		DECLARE @PortalNameID INT=19
		DECLARE @CreatedOrModifiedBy INT=55
		DECLARE @ResumeID INT=0
		DECLARE @FlagID INT = 21

		INSERT INTO [dbo].[CandidateMaster] (					
					FirstName					
					,LastName					
					,Email					
					,ProfileUpdatedOn						
					,Mobile					
					,CreatedBy
					,CreatedDate					
					,CompanyID
					)
				VALUES (					
					RTRIM(LTRIM(@FirstName))					
					,RTRIM(LTRIM(@LastName))					
					,RTRIM(LTRIM(LOWER(@Email)))					
					,GETDATE()								
					,@Mobile					
					,@CreatedOrModifiedBy
					,GETDATE()					
					,@CompanyID
					)

				SET @CandidateID = IDENT_CURRENT('CandidateMaster')

		IF (@CandidateID <> 0)
			BEGIN					
				--Address Master
				SET @ID=0	
				DECLARE @AddressID INT=0		

				SELECT @AddressID=AddressID 
					FROM CandidateContactTxn WITH(NOLOCK)
						WHERE CandidateID = @CandidateID						
											
						IF(@ZIPCodeID > 0) 
							BEGIN		
								IF NOT EXISTS (SELECT 1 FROM CandidateContactTxn WITH (NOLOCK) 
									WHERE CandidateID = @CandidateID)
 									BEGIN
										INSERT INTO [dbo].[AddressMaster](Address1,Address2,ZIPCodeID,CompanyID)
											VALUES ( RTRIM(LTRIM(@Address1)),NULL,@ZIPCodeID,@CompanyID) 

										SET @AddressID=IDENT_CURRENT('AddressMaster') 
										IF @AddressID > 0 
											BEGIN
												INSERT INTO  CandidateContactTxn(AddressID,CandidateID,CompanyID )
												VALUES(@AddressID,@CandidateID,@CompanyID )
											END 
										END								
							END						
					
				--ADD CANDIDATEPORTAL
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
									,NULL
									,@CandidateID
									,@CreatedOrModifiedBy
									,@CompanyID
									)
							END												
					END				

				--add CandidateResume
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
							concat(RTRIM(LTRIM(@FirstName)),'_resume')
							,NULL
							,getdate()
							,@CandidateID
							,@CompanyID
							)
							SET @ResumeID = IDENT_CURRENT('CandidateResume')
					END
				
				--add dispaly CandidateResume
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
							NULL
							,@CandidateID
							,@CompanyID
							)
					END

			
			IF (@ResumeID = 0 or @ResumeID is null)
				BEGIN
					SELECT @ResumeID = ResumeID
					FROM CandidateResume  WITH(NOLOCK)
					WHERE CandidateID = @CandidateID
				END


				Declare @InstitutionName varchar(250) = NULL
				Declare @EduAddress1 varchar(500) = NULL
				Declare @EduZIPCodeID int = NULL
				
				SELECT  @InstitutionName = [InstitutionName],
						@EduAddress1 = [Address1],
						@EduZIPCodeID = [ZIPCodeID]
					FROM SchoolRegistrationCode WITH(NOLOCK)
					WHERE RegistrationCode = @RegistrationCode

			IF (@ResumeID <> 0)
			BEGIN --add/update ResumeEducation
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
						,CompanyID 
						)  
					VALUES 
						(            
						@DegreeName
						,@InstitutionName
						,NULL
						,@PassingYear
						,@IsGraduate
						,@Major
						,@Minor
						,@ResumeID
						,@Address1
						,@EduZIPCodeID
						,@CompanyID 
						) 
			END

			IF (@FlagID <> 0)
			BEGIN
				INSERT INTO CandidateFlag
						(
						  CandidateID,
						  FlagID,
						  Comment,
						  CompanyID
						)
						VALUES(@CandidateID,@FlagID,NULL,@CompanyID)
			END


			IF(@RegistrationCode IS NOT NULL)
			BEGIN
				INSERT INTO CandidateRegistrationCodeTxn
				   (
					CandidateID,
					SchoolRegistrationCode			
					)	
				VALUES
				   (
					@CandidateID
				   ,@RegistrationCode
				   )

				Declare @CanEmail VARCHAR(255) = ''

			   SET @CanEmail = (Select Email From CandidateMaster WITH(NOLOCK) WHERE CandidateID = @CandidateID)

			   EXEC Usp_Career_SendMailForResumeUpload @CandidateID , @CanEmail

			END

			END

		SELECT @CandidateID

		SET NOCOUNT OFF;

	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

