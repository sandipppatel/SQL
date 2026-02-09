
CREATE PROCEDURE [dbo].[Usp_SC_Linked_Server_Clone_ExperienceDetail]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 7 DEC 2024
-- Description:	clone the candidate data
-- =============================================
@LinkID AS UNIQUEIDENTIFIER = NULL,
@ED_LinkID UNIQUEIDENTIFIER = NULL,					
@ED_TotalYears NUMERIC(5,2)=NULL,
@ED_USExperience NUMERIC(5,2)=NULL,
@ED_Notes VARCHAR(MAX)=NULL,
@ED_ResumeLinkID UNIQUEIDENTIFIER = NULL,
@ED_ExperiencesLinkID UNIQUEIDENTIFIER = NULL,
@CompanyID INT =1    
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @CandidateID AS INT;
		DECLARE	@ResumeID INT=0,
			@ExperiencesID INT=0
			
		SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID AND CompanyID=@CompanyID	
		SELECT @ResumeID=ResumeID FROM CandidateResume CM WITH(NOLOCK) WHERE LinkID=@ED_ResumeLinkID AND CandidateID=@CandidateID
		SELECT @ExperiencesID=ExperiencesID FROM ResumeExperiences CM WITH(NOLOCK) WHERE LinkID=@ED_ExperiencesLinkID
			IF(@CandidateID>0)
			BEGIN
				IF(@ResumeID=0)
					BEGIN
						INSERT INTO CandidateResume (ResumeLabel, ResumeContent,CreatedDate, CandidateID,LinkID,CompanyID)  
						VALUES (NULL, NULL, GETDATE(), @CandidateID,@ED_ResumeLinkID,@CompanyID);
						SET @ResumeID=IDENT_CURRENT('CandidateResume')
					END
				IF(@ResumeID>0 AND @ExperiencesID=0)
					BEGIN
						INSERT INTO ResumeExperiences (ResumeID, LinkID,CompanyID)  
						VALUES (@ResumeID, @ED_ExperiencesLinkID,@CompanyID);
						SET @ExperiencesID=IDENT_CURRENT('ResumeExperiences')
					END
				IF (@ED_LinkID IS NOT NULL AND @ExperiencesID>0)
					BEGIN
						IF NOT EXISTS (SELECT TOP 1	1
								FROM ExperienceDetail WITH (NOLOCK)
								WHERE LinkID = @ED_LinkID AND ExperiencesID=@ExperiencesID)
							BEGIN
								INSERT INTO ExperienceDetail (TotalYears, USExperience,Notes,ExperiencesID,LinkID,CompanyID)
									VALUES (@ED_TotalYears, @ED_USExperience, @ED_Notes, @ExperiencesID,@ED_LinkID,@CompanyID);
							END;
						ELSE					
							BEGIN
								UPDATE ExperienceDetail
								SET TotalYears = @ED_TotalYears
								   ,USExperience = @ED_USExperience
								   ,Notes=@ED_Notes
								WHERE LinkID=@ED_LinkID AND ExperiencesID=@ExperiencesID;
							END;
					END;
			END		
	END TRY
	BEGIN CATCH		
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

