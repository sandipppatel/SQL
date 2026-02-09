CREATE PROCEDURE [Beta_Usp_Career_IU_ResumeSkillDetail]
-- =============================================
-- Author		: Apeksha Patel
-- Create date	: 22-March-2019
-- Description	: Insert/update/delete SkillDetail -for iud- will return list of Resume skill of individual candidate
/*
 	Parameters	:	EXEC	 [dbo].[Beta_Usp_Career_IU_ResumeSkillDetail]
		@SkillDetailID = 2122845,
		@SkillsID = 844202,
		@SkillID = 30982,
		@SkillLevelID = 1,
		@LastUsed = 1998,
		@YearsUsed = 2.00,
		@ResumeID = 845900   */
-- =============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- 1)         Sunil Jadhav       23 oct 2023    Ai module Skill detail Prority level    Added A loop and calling a SP to update Priority level in SkillDetailPriorityLevelTable 
-- =============================================
	-- Add the parameters for the stored procedure here		
	     @SkillDetailID INT=0
		,@SkillsID INT=0--for Resume skill
		,@SkillID INT=0--from skillmaster 
		,@SkillLevelID INT=0
		,@LastUsed INT=null
		,@YearsUsed NUMERIC(8,2)=null
		,@ResumeID INT=0


AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	DECLARE @ID INT=0
	if(@LastUsed=0)
		begin
			set @LastUsed=null
		end
	--inset for ResumeSkill(Need to add only once)
	IF(@ResumeID<>0 and @SkillsID=0)
		BEGIN
			IF EXISTS (SELECT 1 FROM CandidateResume WITH(NOLOCK) WHERE ResumeID=@ResumeID)--CHECK FOR FK
				BEGIN
					INSERT INTO [dbo].[ResumeSkills](ResumeID)  
								VALUES (@ResumeID) 
					SET  @SkillsID=IDENT_CURRENT('ResumeSkills')
				END
		END
 
	SELECT @SkillsID=SkillsID FROM [ResumeSkills] WITH(NOLOCK) WHERE ResumeID=@ResumeID
	
	IF (EXISTS (SELECT 1 FROM SkillMaster WITH(NOLOCK) WHERE SkillID=@SkillID)--CHECK FOR FK
		AND EXISTS (SELECT 1 FROM SkillLevelMaster WITH(NOLOCK) WHERE SkillLevelID=@SkillLevelID)--CHECK FOR FK
		)
		BEGIN
			IF(@SkillDetailID=0)
				BEGIN
					INSERT INTO [dbo].[SkillDetail]
							(
								 SkillsID
								,SkillID
								,SkillLevelID
								,LastUsed
								,YearsUsed
							)
							VALUES
							(
								 @SkillsID
								,@SkillID
								,@SkillLevelID
								,@LastUsed
								,@YearsUsed
							)
					SET @ID=IDENT_CURRENT('SkillDetail')

					DECLARE @PriorityLevel INT =0,
					        @UserID INT = 2600

				SET @PriorityLevel =(SELECT Max (PriorityLevel)+ 1 FROM SkillDetailPriorityLevel WITH (NOLOCK) 
					WHERE SkillDetailID in (SELECT SkillDetailID FROM SkillDetail WITH (NOLOCK) WHERE  SkillsID=@SkillsID))
				IF(@ID <> 0)
				BEGIN
					EXEC USP_AI_IU_SkillDetailPriorityLevel @ID, @PriorityLevel, @UserID
				END

				END
			ELSE
				BEGIN
					IF EXISTS (SELECT 1 FROM SkillDetail WITH(NOLOCK) WHERE SkillDetailID=@SkillDetailID) --Check PK	
					BEGIN
						UPDATE [dbo].SkillDetail
								SET	SkillsID=@SkillsID
									,SkillID=@SkillID
									,SkillLevelID=@SkillLevelID
									,LastUsed=@LastUsed
									,YearsUsed=@YearsUsed
								WHERE SkillDetailID=@SkillDetailID

								SET @ID = @SkillDetailID

						SET @PriorityLevel =(SELECT Max (PriorityLevel)+ 1 FROM SkillDetailPriorityLevel WITH (NOLOCK) 
							WHERE SkillDetailID in (SELECT SkillDetailID FROM SkillDetail WITH (NOLOCK) WHERE  SkillsID=@SkillsID))
						IF(@ID <> 0)
						BEGIN
							EXEC USP_AI_IU_SkillDetailPriorityLevel @ID, @PriorityLevel, @UserID
						END


					END
				END
				
			EXEC [Beta_Usp_Career_Get_Resume_SkillDetail] @ResumeID=@ResumeID
		END
	ELSE IF(@SkillDetailID<>0)--for delete skilldetails
		BEGIN
			SELECT @SkillDetailID=SkillDetailID,@ResumeID=rs.ResumeID
				FROM SkillDetail sd WITH(NOLOCK) 
					LEFT JOIN 	ResumeSkills rs with (nolock) ON rs.SkillsID=sd.SkillsID
				WHERE SkillDetailID=@SkillDetailID  --Check PK	
			IF (@SkillDetailID<>0 and @ResumeID<>0)
				BEGIN
					DELETE [dbo].SkillDetail WHERE SkillDetailID=@SkillDetailID
					SET @ID = @SkillDetailID
					EXEC [Beta_Usp_Career_Get_Resume_SkillDetail] @ResumeID=@ResumeID
				END
			
		END
	
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

