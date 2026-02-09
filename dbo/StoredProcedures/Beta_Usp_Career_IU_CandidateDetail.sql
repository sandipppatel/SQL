CREATE PROCEDURE [Beta_Usp_Career_IU_CandidateDetail]
	-- =============================================
	-- Author		: Apeksha Patel
	-- Create date	: 25-March-2019
	-- Description	: Insert/Update the records in CandidateDetail  Table.
	-- Parameters	: Exec [Beta_Usp_Career_IU_CandidateDetail] 
	-- =============================================
	-- Add the parameters for the stored procedure here		
	 @TotalYears NUMERIC(5, 2) = NULL
	,@USExperience NUMERIC(5, 2) = NULL
	,@Notes VARCHAR(max) = NULL
	,@ExperiencesID INT = 0
	,@ExperienceDetailID INT = 0
	,@JobSearchPriorityID INT = 0
	,@CompanyID INT = 0
	,@JobTypeIDs VARCHAR(MAX) = NULL
	,@MinSalary NUMERIC(18, 2) = 0
	,@MaxSalary NUMERIC(18, 2) = 0
	,@IsNegotiable BIT = 0
	,@PayRateTypeID INT = NULL
	,@CandidateID INT = 0
	,@ResumeID INT = 0
	,@Relocation BIT=0
	,@AvailablityDate DATETIME=NULL
     ,@AvailableWithIn VARCHAR(100)=NULL
	,@Comment VARCHAR(200)=NULL
	,@CandidateJobLocationID INT = 0
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

		DECLARE @ID INT = 0

		IF (@CandidateID <> 0)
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
			--EXEC [dbo].[usp_IU_CandidateVisa] 
			--	 @VisaID
			--	,@VisaExpiryDate
			--	,@CandidateID
			--	,@VisaNote

			--add/update CandidateRating
			--EXEC [dbo].[usp_IU_CandidateRating] @CandidateRatingID
			--	,@CandidateID
			--	,@SkillTypeID
			--	,@SkillLevelID
			--	,@Comment
			--	,@UserID

			--add/update JobSearchPriority
			IF(@JobSearchPriorityID <>0)	
			BEGIN 
			EXEC [dbo].[Beta_usp_IU_CandidateJobSearchPriority] @JobSearchPriorityID
				,@CandidateID
				,@CompanyID
			END;	

			--add/update JobTypeTypes
			IF @JobTypeIDs IS NOT Null
			BEGIN
			EXEC @ID = [dbo].[Beta_usp_IU_Candidate_JobTypeTypes] @CandidateID
			,@JobTypeIDs
			,@CompanyID
			END;
			

			IF @CandidateJobLocationID IS NOT Null OR @CandidateJobLocationID > 0 
			BEGIN
			EXEC [dbo].[Beta_usp_IU_CandidatePreferredJobLocation] @CandidateJobLocationID = @CandidateJobLocationID  
					, @CandidateID =@CandidateID
			END;

			UPDATE [dbo].[CandidateMaster]
				SET Relocation=@Relocation
				WHERE  CandidateID =@CandidateID 

			--add/update CandidateSalary
			EXEC @ID = [dbo].[Beta_usp_IU_CandidateSalary]
				 @MinSalary
				,@MaxSalary
				,@IsNegotiable
				,@PayRateTypeID
				,@CandidateID
				,@CompanyID

			IF (@ResumeID = 0)
			BEGIN
				SELECT @ResumeID = ResumeID
				FROM CandidateResume  WITH(NOLOCK)
				WHERE CandidateID = @CandidateID
			END

			IF (@ResumeID <> 0)
			BEGIN
				--add/update ResumeEducation
				--EXEC [dbo].usp_IU_ResumeEducation @DegreeName
				--	,@InstitutionName
				--	,@EducationDetails
				--	,@PassingYear
				--	--,@CandidateEducationID
				--	,@ResumeID
				--	,@IsGraduate
				--	,@Major
				--	,@Minor
				--	,@InsAddress1
				--	,@InsAddress2
				--	,@InsZIPCode
				--	,@InsZIPCodeID
				--	,@InsAddressID

				--add/update ResumeExperience
				IF (NOT EXISTS(SELECT 1 FROM ResumeExperiences WITH(NOLOCK) WHERE ResumeID = @ResumeID))
					--insert
				BEGIN
					INSERT INTO [dbo].ResumeExperiences ([ResumeID])
					VALUES (@ResumeID)

					SET @ExperiencesID = IDENT_CURRENT('ResumeExperiences') 
				END

				SELECT @ExperiencesID

				EXEC  dbo.Beta_usp_IU_Candidate_ExperienceDetail @TotalYears
					,@USExperience
					,@Notes
					,@ExperiencesID
					,@ExperienceDetailID
					,@CompanyID
					,@ExperienceDetailID OUTPUT

					--Need to ask
				--EXEC @ID = dbo.usp_IU_ExperienceJobTitle 
				--	@JobTitleID
				--	,@JobTitleText
				--	,@ExperienceJobTitleID
				--	,@ExperienceDetailID
			END

			IF((@AvailableWithIn IS NOT NULL AND @AvailableWithIn!='')
					OR (@AvailablityDate IS NOT NULL AND @AvailablityDate!=''))
			 BEGIN

				Exec dbo.Beta_usp_IU_Candidate_Availability 
				 @AvailablityDate
				,@AvailableWithIn
				,@Comment
				,@CandidateID
				,@CompanyID
			END


		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

