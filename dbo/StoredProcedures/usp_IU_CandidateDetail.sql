CREATE PROCEDURE [usp_IU_CandidateDetail]
	-- =============================================
	-- Author		: Sandip Patel.
	-- Create date	: 06-10-2015
	-- Description	: Insert/Update the records in CandidateDetail  Table.
	-- Parameters	: Exec [usp_IU_CandidateDetail] 
	-- =============================================
	-- Change History
    -- Sr.No         Name              Date                   change													Reason
    -- 1)     Anugrah Shrivastava  28 Dec 2022      Added ELSE condition to set @ExperiencesID if already exists	@ExperiencesId was 0 if already exists. UPDATE query failed
	-- =============================================
	-- Add the parameters for the stored procedure here		
	

	 @TotalYears NUMERIC(5, 2) = NULL
	,@USExperience NUMERIC(5, 2) = NULL
	,@Notes VARCHAR(max) = NULL
	,@ExperiencesID INT = 0
	,@ExperienceDetailID INT = 0

	,@JobTitleID INT = 0
	,@JobTitleText VARCHAR(200) = NULL
	,@ExperienceJobTitleID INT = 0

	,@JobSearchPriorityID INT = NULL
	--,@CandidateJobSearchPriorityID INT = 0
	
	,@JobTypeIDs VARCHAR(MAX) = NULL
	,@MinSalary NUMERIC(18, 2) = 0
	,@MaxSalary NUMERIC(18, 2) = 0
	,@IsNegotiable BIT = 0
	,@PayRateTypeID INT = NULL
	--,@SalaryID INT = 0
	
	,@DegreeName VARCHAR(255) = NULL
	,@InstitutionName VARCHAR(255) = NULL
	,@EducationDetails VARCHAR(max) = NULL
	,@PassingYear INT = NULL
	--,@CandidateEducationID INT = 0
	,@IsGraduate BIT = 0
	,@Major VARCHAR(50) = NULL
	,@Minor VARCHAR(50) = NULL
	,@InsAddress1 VARCHAR(200) = NULL
	,@InsAddress2 VARCHAR(200) = NULL
	,@InsZIPCode NVARCHAR(15) = NULL
	--,@InsZIPCodeID INT = 0
	,@InsAddressID INT = NULL

	--,@CandidateVisaID INT = 0
	,@VisaID INT = 0
	,@VisaExpiryDate DATETIME = NULL	
	
	,@CandidateRatingID INT = 0
	,@SkillTypeID INT = 1 --default for communication skill
	,@SkillLevelID INT = 0
	,@Comment VARCHAR(max) = NULL
	,@UserID INT = 0
	
	,@CandidateID INT = 0
	,@ResumeID INT = 0
	,@VisaNote	varchar(500)= NULL

	
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

		DECLARE @ID INT = 0

		IF (@CandidateID <> 0 AND NOT EXISTS(Select 1 from vw_HiredCandidateList Vw WITH(NOLOCK) WHERE VW.CandidateID = @CandidateID))
		BEGIN
		
		
		--	---- COMMENT BY SANDIP ON 01022016
		--	--- add/update addressmaster
		--	--EXEC dbo.usp_IU_AddressMaster @Address1
		--	--	,@Address2
		--	--	,@ZIPCode
		--	--	,@AddressID
		--	--	,@ID OUTPUT

		--	--add [CandidateContactTxn] for new address
		----IF (
		--		--@AddressID = 0
		--		 ---  AND @ID != 0   --- COMMENT BY SANDIP ON 01022016
		--		--AND 
		--IF(	NOT EXISTS (
		--			SELECT 1
		--				FROM CandidateContactTxn WITH(NOLOCK)
		--				WHERE CandidateID = @CandidateID
		--				)
		--			)
		--	BEGIN
			
		--		--- ADD BY SANDIP ON 01022016
		--		--add/update addressmaster
		--		EXEC dbo.usp_IU_AddressMaster @Address1
		--			,@Address2
		--			,@ZIPCode
		--			,@AddressID
		--			,@ID OUTPUT



		--		INSERT INTO [dbo].[CandidateContactTxn] (
		--			[AddressID]
		--			,[CandidateID]
		--			)
		--		VALUES (
		--			@ID
		--			,@CandidateID
		--			)
		--	END
		--ELSE --- ADD BY SANDIP ON 01022016
		--	BEGIN
		--		DECLARE @CCTAddressID INT = 0
		--		SELECT @CCTAddressID = AddressID
		--				FROM CandidateContactTxn WITH(NOLOCK)
		--				WHERE CandidateID = @CandidateID
				
		--		EXEC dbo.usp_IU_AddressMaster @Address1
		--			,@Address2
		--			,@ZIPCode
		--			,@CCTAddressID
		--			,@ID OUTPUT
		--	end
			
			
			
			
			--add/update VisaMaster
			EXEC [dbo].[usp_IU_CandidateVisa] 
				 @VisaID
				,@VisaExpiryDate
				,@CandidateID
				,@VisaNote

			--add/update CandidateRating
			EXEC [dbo].[usp_IU_CandidateRating] @CandidateRatingID
				,@CandidateID
				,@SkillTypeID
				,@SkillLevelID
				,@Comment
				,@UserID

			--add/update JobSearchPriority
			EXEC [dbo].[usp_IU_JobSearchPriority] @JobSearchPriorityID
				--,@CandidateJobSearchPriorityID
				,@CandidateID

			--add/update JobTypeTypes
			EXEC @ID = [dbo].[usp_Candidate_JobTypeTypes] @CandidateID
				,@JobTypeIDs

			--add/update CandidateSalary
			EXEC @ID = [dbo].[usp_IU_CandidateSalary] @MinSalary
				,@MaxSalary
				,@IsNegotiable
				,@PayRateTypeID
				--,@SalaryID
				,@CandidateID

			IF (@ResumeID = 0)
			BEGIN
				SELECT @ResumeID = ResumeID
				FROM CandidateResume  WITH(NOLOCK)
				WHERE CandidateID = @CandidateID
			END

			IF (@ResumeID <> 0)
			BEGIN
				--add/update ResumeEducation
				EXEC [dbo].usp_IU_ResumeEducation @DegreeName
					,@InstitutionName
					,@EducationDetails
					,@PassingYear
					--,@CandidateEducationID
					,@ResumeID
					,@IsGraduate
					,@Major
					,@Minor
					,@InsAddress1
					,@InsAddress2
					,@InsZIPCode
					,0
					,@InsAddressID

				--add/update ResumeExperience
				IF (NOT EXISTS(SELECT 1 FROM ResumeExperiences WITH(NOLOCK) WHERE ResumeID = @ResumeID))
					--insert
				BEGIN
					INSERT INTO [dbo].ResumeExperiences ([ResumeID])
					VALUES (@ResumeID)

					SET @ExperiencesID = IDENT_CURRENT('ResumeExperiences') 
				END

				ELSE
				BEGIN
					SET @ExperiencesID = (SELECT TOP 1 ExperiencesID FROM ResumeExperiences WITH(NOLOCK) WHERE ResumeID = @ResumeID)
				END

				SELECT @ExperiencesID

				EXEC  dbo.usp_IU_ExperienceDetail @TotalYears
					,@USExperience
					,@Notes
					,@ExperiencesID
					,@ExperienceDetailID
					,@ExperienceDetailID OUTPUT

				EXEC @ID = dbo.usp_IU_ExperienceJobTitle @JobTitleID
					,@JobTitleText
					,@ExperienceJobTitleID
					,@ExperienceDetailID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

