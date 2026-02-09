
CREATE PROCEDURE [Beta_usp_IU_Candidate_Rating]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 09-05-2019
-- Description	: Insert/update CandidateRating
-- Parameters	: Exec [Beta_usp_IU_Candidate_Rating] 1,13,NULL,514514
-- =============================================
@CandidateRatingID INT=0
,@CandidateID INT=0
,@SkillTypeID INT=0
,@SkillLevelID INT=0
,@Comment VARCHAR(MAX)=NULL
,@UserID INT=0
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	DECLARE @ID INT=0
	
	IF(@CandidateID<>0)
		BEGIN
		IF(@CandidateRatingID=0)
			BEGIN
				IF(@SkillTypeID!=0 and @SkillLevelID!=0 and  @UserID <> 0)		
					--insert
					BEGIN
						INSERT INTO [dbo].[CandidateRating]
							(CandidateID
							,SkillTypeID
							,SkillLevelID
							,Comment
							,UserID
							,CreatedDate
							,CompanyID
							)  
						VALUES 
						(	@CandidateID
							,@SkillTypeID
							,@SkillLevelID
							,@Comment
							,@UserID
							,GETDATE()
							,@CompanyID
						) 
						SET  @ID=SCOPE_IDENTITY()
					END
			END
		--update
		ELSE
			BEGIN
				IF(@SkillTypeID!=0 and @SkillLevelID!=0 and @UserID<>0)		
					BEGIN
						UPDATE  [dbo].[CandidateRating] 
							SET  CandidateID =@CandidateID
								,SkillTypeID=@SkillTypeID
								,SkillLevelID=@SkillLevelID
								,Comment=@Comment
								,UserID=@UserID
								,CreatedDate=GETDATE()
						WHERE CandidateRatingID=@CandidateRatingID	AND CompanyID=@CompanyID
					END
				ELSE
					BEGIN
						DELETE [dbo].[CandidateRating] 
							WHERE CandidateRatingID=@CandidateRatingID	AND CompanyID=@CompanyID
					END
				SET  @ID=@CandidateRatingID
			END
	
		END
	SELECT  @ID      
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

