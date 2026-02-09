

CREATE PROCEDURE [dbo].[Usp_SC_Linked_Server_Clone_SkillDetail]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 7 DEC 2024
-- Description:	clone the candidate data
-- =============================================
@LinkID AS UNIQUEIDENTIFIER = NULL,
@SD_LinkID UNIQUEIDENTIFIER = NULL,
@SD_ResumeLinkID UNIQUEIDENTIFIER = NULL,
@SD_SkillsID UNIQUEIDENTIFIER = NULL,
@SD_LastUsed INT=NULL,
@SD_YearsUsed NUMERIC(5,2)=NULL,
@SD_SkillLevelName VARCHAR(100)=NULL,
@SD_SkillName VARCHAR(1000)=NULL,
@CompanyID INT =1    
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @CandidateID AS INT;
		DECLARE @ResumeID INT=0,
			@SkillsID INT=0,
			@SkillID INT=0,
			@SkillLevelID INT=0;
			
		SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID AND CompanyID=@CompanyID	
		SELECT @ResumeID=ResumeID FROM CandidateResume CM WITH(NOLOCK) WHERE LinkID=@SD_ResumeLinkID AND CandidateID=@CandidateID
		SELECT @SkillsID=SkillsID FROM ResumeSkills CM WITH(NOLOCK) WHERE LinkID=@SD_SkillsID AND ResumeID=@ResumeID
		SELECT @SkillLevelID=SkillLevelID FROM SkillLevelMaster CM WITH(NOLOCK) WHERE SkillLevelName=@SD_SkillLevelName
		SELECT @SkillID=SkillID FROM SkillMaster CM WITH(NOLOCK) WHERE SkillName=@SD_SkillName
		
		IF(@SkillID IS NULL)
			BEGIN
				SET @SkillID=0
			END
		IF(@SkillLevelID IS NULL)
			BEGIN
				SET @SkillLevelID=0
			END
		IF(@CandidateID>0)
			BEGIN
				IF(@ResumeID=0)
					BEGIN
						INSERT INTO CandidateResume (ResumeLabel, ResumeContent,CreatedDate, CandidateID,LinkID,CompanyID)  
						VALUES (NULL, NULL, GETDATE(), @CandidateID,@SD_ResumeLinkID,@CompanyID);
						SET @ResumeID=IDENT_CURRENT('CandidateResume')
					END
				IF(@ResumeID>0 AND @SkillsID=0)
					BEGIN
						INSERT INTO ResumeSkills (ResumeID, LinkID,CompanyID)  
						VALUES (@ResumeID, @SD_SkillsID,@CompanyID);
						SET @SkillsID=IDENT_CURRENT('ResumeSkills')
					END
				IF (@SD_LinkID IS NOT NULL AND @SkillsID>0 AND @SkillID>0 AND @SkillLevelID>0)
					BEGIN
						IF NOT EXISTS (SELECT TOP 1	1
								FROM SkillDetail WITH (NOLOCK)
								WHERE LinkID = @SD_LinkID AND SkillsID=@SkillsID)
							BEGIN
								INSERT INTO SkillDetail (SkillsID,SkillID,SkillLevelID,LastUsed,YearsUsed,CompanyID,LinkID)
									VALUES (@SkillsID, @SkillID, @SkillLevelID, @SD_LastUsed,@SD_YearsUsed,@CompanyID,@SD_LinkID);
							END;
						ELSE					
							BEGIN
								UPDATE SkillDetail
								SET SkillID = @SkillID
								   ,SkillLevelID = @SkillLevelID
								   ,LastUsed=@SD_LastUsed
								   ,YearsUsed=@SD_YearsUsed
								WHERE LinkID=@SD_LinkID AND SkillID=@SkillsID;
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

