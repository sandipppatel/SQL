
CREATE PROCEDURE  [Usp_SC_JobSeeker_IU_Resume]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 09 SEPT 2022
-- Description	: Insert or Update job seeker resume and skill
-- =============================================
@CandidateID INT=0
,@TotalYears INT=0
,@ResumeSummary VARCHAR(MAX)=NULL
,@ExecutiveSummary VARCHAR(MAX)=NULL
,@CompanyID INT=1
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		DECLARE @ID INT=0,@ResumeID INT=0,@ExperiencesID INT=0,@SkillsID INT=0
		
		

		IF(@CandidateID>0)
			BEGIN
				IF NOT EXISTS(SELECT 1 FROM CandidateProfessionalSummaryDetails WITH(NOLOCK) WHERE CandidateID=@CandidateID)
					BEGIN
						INSERT INTO CandidateProfessionalSummaryDetails(ResumeSummary,ExecutiveSummary,ManagementSummary,CandidateID,UserID,CreatedOrModifiedDate,CompanyID)
						VALUES(@ResumeSummary,@ExecutiveSummary,NULL,@CandidateID,NULL,GETDATE(),@CompanyID)
					END
				ELSe
					BEGIN
						UPDATE CandidateProfessionalSummaryDetails
							SET ResumeSummary=@ResumeSummary
							,ExecutiveSummary=@ExecutiveSummary
						WHERE CandidateID=@CandidateID 
					END		
				
			END

    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

