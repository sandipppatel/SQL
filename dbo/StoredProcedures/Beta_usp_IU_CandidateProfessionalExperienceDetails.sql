
CREATE PROCEDURE [Beta_usp_IU_CandidateProfessionalExperienceDetails]
-- =============================================
--		Author : Sweta Rana
-- Create date : 27-05-2020
-- Description : Insert/update Candidate RchilliSkillDetails
-- =============================================
	-- Add the parameters for the stored procedure here
@CandidateID INT = 0,
@CandidateProfessionalExperienceDetailsID INT = 0,
--@CandidateProfessionalSummaryDetailsID INT=0,
--@ResumeSummary varchar(max) = NULL,
--@ExecutiveSummary varchar(max)=NULL,
--@ManagementSummary varchar(max)=NULL,
@AverageStay INT=0,
@Achievements varchar(2000)=NULL,
@GapPeriod varchar(250)=NULL,
@LinkedInProfile varchar(250)=NULL,
@Certificates varchar(max)=NULL,
@CreatedBy INT=0,
@CompanyID tinyint=0
--@ExperienceCertifcates Beta_CandidateProfessionaCertificationType READONLY

	AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
		Declare @ExperiencesID INT=0;
		DECLARE @ID INT=0
	   IF(@CandidateID > 0)
		  BEGIN
			 SET @ExperiencesID = (SELECT RE.ExperiencesID from ResumeExperiences RE WITH(NOLOCK) 
						  LEFT JOIN CandidateResume CR WITH(NOLOCK) ON RE.ResumeID=CR.ResumeID
						  Where CR.CandidateID=@CandidateID
						  );
		  IF(@ExperiencesID > 0 AND @CandidateProfessionalExperienceDetailsID=0)
		  BEGIN 
			  IF NOT EXISTS(Select 1 from CandidateProfessionalExperienceDetails cpe WITH(NOLOCK) WHERE cpe.ExperiencesID = @ExperiencesID AND CompanyID=@CompanyID)
				    BEGIN
			--INSER CANDIDATE PROFESSIONAL EXPERIENCE DETAILS
				    INSERT INTO [dbo].[CandidateProfessionalExperienceDetails]
					  ([AverageStay]
					  ,[GapPeriod]
					  ,[Achievements]
					  ,[LinkedInProfileUrl]
					  ,[Certification]
					  ,[ExperiencesID]
					  ,[CreatedBy]
					  ,[CreatedOrModifiedDate]
					  ,[CompanyID])
					  Values(@AverageStay,
					  LTRIM(RTRIM(@GapPeriod)),
					  LTRIM(RTRIM(@Achievements)),
					  @LinkedInProfile,
					  LTRIM(RTRIM(@Certificates)),
					  @ExperiencesID,
					  @CreatedBy,
					  GetDATE(),
					  @CompanyID)

					  SET @ID=IDENT_CURRENT('CandidateProfessionalExperienceDetails')
			END
			END
				ELSE IF(@ExperiencesID > 0 AND @CandidateProfessionalExperienceDetailsID > 0)
				    BEGIN
					   UPDATE CandidateProfessionalExperienceDetails 
					   SET AverageStay=@AverageStay,
					   GapPeriod=@GapPeriod,
					   Achievements=@Achievements,
					   LinkedInProfileUrl=@LinkedInProfile,
					   Certification=@Certificates,
					   CreatedBy = @CreatedBy,
					  CreatedOrModifiedDate=GETDATE()
					  WHERE ExperiencesID=@ExperiencesID
					  AND CandidateProfessionalExperienceDetailsID=@CandidateProfessionalExperienceDetailsID
					  AND CompanyID=@CompanyID

					  SET @ID=@CandidateProfessionalExperienceDetailsID

END
			
				

		   --INSERT CANDIDATE PROFESSIONAL SUMMARY DETAILS
		   
		 --  IF NOT EXISTS(Select 1 from CandidateProfessionalSummaryDetails cps WITH(NOLOCK) WHERE cps.CandidateID = @CandidateID AND CompanyID=@CompanyID)
			--BEGIN
			--	IF(@ResumeSummary IS NOT NULL OR @ExecutiveSummary IS NOT NULL OR @ManagementSummary IS NOT NULL)
			--	BEGIN
			--	    INSERT INTO [dbo].[CandidateProfessionalSummaryDetails]
			--		  ([ResumeSummary]
			--		  ,[ExecutiveSummary]
			--		  ,[ManagementSummary]
			--		  ,[CandidateID]
			--		  ,[UserID]
			--		  ,[CreatedOrModifiedDate]
			--		  ,[CompanyID])
			--		  VALUES
			--		  (
			--		   LTRIM(RTRIM(@ResumeSummary)),
			--		  LTRIM(RTRIM( @ManagementSummary)),
			--		  LTRIM(RTRIM(@ExecutiveSummary)),
			--		   @CandidateID,
			--		   @CreatedBy,
			--		   GETDATE(),
			--		   @CompanyID
			--		  )
			--	END
			--END
		 -- ELSE
			-- BEGIN 
			--	UPDATE [dbo].[CandidateProfessionalSummaryDetails]
			--	    SET ResumeSummary=@ResumeSummary,
			--	    ManagementSummary=@ManagementSummary,
			--	    ExecutiveSummary=@ExecutiveSummary
			--	WHERE CandidateID=@CandidateID
			--	AND CompanyID=@CompanyID 
			-- END
		SELECT @ID
		END

	   

END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

