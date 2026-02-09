CREATE PROCEDURE [usp_AI_IU_CandidateProfessionalExperienceDetails]
/*
-- =============================================
--		Author : Sweta Rana
-- Create date : 2-9-2021
-- Description : Insert/update Candidate Rchilli Professional experience Details
-- =============================================
Change History 
Sr.No         Name                Date                   change                                               Reason
1)     Anugrah Shrivastava     28 Dec 2022      Updated ELSE condition for UPDATE statement          Record was not getting updated if already exist
2)	   Anugrah Shrivastava     14 July 2023     Added line to set @ExperienceDetailID variable       Duplicate records were getting inserted because the default value was zero
3)     Anugrah Shrivastava     22 August 2023   Added ISNULL condition in UPDATE query               Will update only those parameters which are passed
4)     Sunil Jadhav            26 Nov 2023      Updated logic To tunne the performance           to avoid unnessesory reads in where condition
	-- Add the parameters for the stored procedure here
*/
@CandidateID INT = 0,
@ResumeID INT = 0,
@CandidateProfessionalExperienceDetailsID INT = 0,
@AverageStay INT=0,
@Achievements varchar(2000)=NULL,
@GapPeriod varchar(250)=NULL,
@LinkedInProfile varchar(250)=NULL,
@Certificates varchar(max)=NULL,
@CreatedBy INT=0,
@CompanyID tinyint=0,
@TotalYears Numeric(5,2)=NULL,
@USExperience Numeric(5,2)=NULL,
@Notes VARCHAR(max)=NULL,
@ExperienceDetailID int=0

AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
		   Declare @ExperiencesID INT=0;
		   DECLARE @ID INT=0
	    IF(@CandidateID > 0)
			BEGIN
				IF (@ResumeID = 0)
				BEGIN
					SELECT @ResumeID = ResumeID
					FROM CandidateResume  WITH(NOLOCK)
					WHERE CandidateID = @CandidateID
				END
				IF (@ResumeID > 0 AND NOT EXISTS(SELECT 1 FROM ResumeExperiences WITH(NOLOCK) WHERE ResumeID = @ResumeID))
						--insert
					BEGIN
						INSERT INTO [dbo].ResumeExperiences ([ResumeID])
						VALUES (@ResumeID)

						SET @ExperiencesID = IDENT_CURRENT('ResumeExperiences') 
					END

				ELSE
				    BEGIN
				    	SELECT TOP 1 @ExperiencesID= ExperiencesID FROM ResumeExperiences WITH(NOLOCK) WHERE ResumeID = @ResumeID
						ORDER BY ExperiencesID Desc
				    END

					SELECT TOP 1 @ExperienceDetailID =ExperienceDetailID FROM ExperienceDetail WITH(NOLOCK) WHERE EXPERIENCESID = @ExperiencesID 

					--SELECT @ExperiencesID

					EXEC  dbo.usp_IU_ExperienceDetail @TotalYears
						,@USExperience
						,@Notes
						,@ExperiencesID
						,@ExperienceDetailID
						,@ExperienceDetailID OUTPUT

		  IF(@ExperiencesID > 0)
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
				ELSE
				    BEGIN
					   UPDATE CandidateProfessionalExperienceDetails 
					   SET AverageStay=ISNULL(@AverageStay,AverageStay),
					   GapPeriod=ISNULL(@GapPeriod,GapPeriod),
					   Achievements=ISNULL(@Achievements,Achievements),
					   LinkedInProfileUrl=ISNULL(@LinkedInProfile,LinkedInProfileUrl),
					   Certification=ISNULL(@Certificates,Certification),
					   CreatedBy = ISNULL(@CreatedBy,CreatedBy),
					  CreatedOrModifiedDate=ISNULL(GETDATE(),CreatedOrModifiedDate)
					  WHERE ExperiencesID=@ExperiencesID
					  AND CompanyID=@CompanyID

					  SET @ID=IDENT_CURRENT('CandidateProfessionalExperienceDetails')
					END
			END

		SELECT @ID
		END

	   

END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

