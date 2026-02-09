

CREATE PROCEDURE [usp_IU_CandidateMaster_SP]
	-- =============================================
	-- Author		: Nikita
	-- Create date	: 28-10-2015 
	-- Update date	: 26-11-2015
	-- Description	: Insert/update Candidate master
						--updated database Check candidate email,mobile and home
	/* Parameters	:
Declare ID int 
EXEC	 [dbo].[usp_IU_CandidateMaster]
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
	@CandidateID INT = 0
	,@Prefix VARCHAR(10) = NULL
	,@FirstName VARCHAR(50) = NULL
	,@MiddleName VARCHAR(30) = NULL
	,@LastName VARCHAR(50) = NULL
	,@SSN VARCHAR(250) = NULL
	,@Birthdate DATETIME = NULL
	,@Email VARCHAR(255) = NULL
	,@Relocation BIT = 0
	,@VerifiedByEmail BIT = 0
	,@AdditionalInfo VARCHAR(max) = NULL
	,@ProfileUpdatedOn DATETIME = NULL
	,@Password NVARCHAR(100) = NULL
	,@Home VARCHAR(15) = NULL
	,@Mobile VARCHAR(15) = NULL
	,@Work VARCHAR(15) = NULL
	,@Extension VARCHAR(10) = NULL
	,@Fax VARCHAR(15) = NULL
	,@OtherPhone VARCHAR(15) = NULL
	,@CreatedOrModifiedBy INT = 0
	,@IsRAR BIT = 0
	,@CountryID INT = 1
	,@ID INT OUTPUT
AS
BEGIN
	BEGIN TRY
		---SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
		--check if candidate with same email or mobile or phone exist.
		DECLARE @PortalNameid INT,@portalName VARCHAR(255)

		SELECT @PortalNameid = PortalNameid,@portalName=PortalNameText FROM PortalNameMaster WITH(NOLOCK)
		WHERE PortalNameText='SourceAbled ATS'

		DECLARE @CountryName VARCHAR(100)
		SELECT @CountryName=CountryName FROM TalentArbor.dbo.CountryMaster WITH(NOLOCK) WHERE Countryid=@Countryid

		IF EXISTS(SELECT 1 FROM CountryMaster WITH(NOLOCK) WHERE CountryName=@CountryName)
		BEGIN
			SET @Countryid=(SELECT Countryid FROM CountryMaster WITH(NOLOCK) WHERE CountryName=@CountryName) 
		END
		ELSE
		BEGIN
			SET @Countryid=NULL
		END

		IF @CountryID IS NULL OR @CountryID='' OR @CountryID=0
		BEGIN
			SET @CountryID=1
		END
		
				--SELECT @CandidateID=CandidateID
				--FROM CandidateMaster cand WITH (NOLOCK)
				--WHERE (
				--		Email = CASE 
				--			WHEN @Email <> ''
				--				AND @Email IS NOT NULL
				--				THEN @Email
				--			END
				--		OR Mobile = CASE 
				--			WHEN @Mobile <> ''
				--				AND @Mobile IS NOT NULL
				--				THEN @Mobile
				--			END
				--		OR Mobile = CASE 
				--			WHEN @Home <> ''
				--				AND @Home IS NOT NULL
				--				THEN @Home
				--			END
				--		OR Home = CASE 
				--			WHEN @Home <> ''
				--				AND @Home IS NOT NULL
				--				THEN @Home
				--			END
				--		OR Home = CASE 
				--			WHEN @Mobile <> ''
				--				AND @Mobile IS NOT NULL
				--				THEN @Mobile
				--			END
				--		)
				--	AND CandidateID <> @CandidateID
				

		
			IF NOT EXISTS(SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE Email=@Email OR Mobile=@Mobile) 
			AND (
					@CandidateID = 0
					OR @CandidateID IS NULL
					)
			BEGIN ----------  Insert record
				INSERT INTO [dbo].[CandidateMaster] (
					Prefix
					,FirstName
					,MiddleName
					,LastName
					,SSN
					,Birthdate
					,Email
					,Relocation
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
					,@Relocation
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

				SET @CandidateID = IDENT_CURRENT('CandidateMaster')	
				
				IF NOT EXISTS
                                     (
                                         SELECT 1
                                         FROM dbo.CandidatePortal WITH (NOLOCK)
                                         WHERE CandidateID = @CandidateID
                                     )
                                         BEGIN
										    INSERT INTO [DBO].[CandidatePortal]
                                             (PortalName,
                                              PortalNameID,
                                              CANDIDATEID,
                                              CreatedDate,
                                              CreatedBy
                                            --  ProfileUrl
                                             )
                                             VALUES
                                             (@PortalName,
                                              @PortalNameid,
                                              @CandidateID,
                                              GETDATE(),
                                              @CreatedOrModifiedBy
                                             -- @ProfileUrl
                                             );
                                         END;
			END
			ELSE
			BEGIN
			   SET @CandidateID=(SELECT TOP 1 Candidateid from CandidateMaster WITH(NOLOCK) WHERE Email=@Email OR Mobile=@Mobile)
			END
			SET @ID = @CandidateID
			
			--IF @CandidateID=1
			--BEGIN

			
			--END;
		
		RETURN @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

