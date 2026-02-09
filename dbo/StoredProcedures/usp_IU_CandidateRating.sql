CREATE PROCEDURE [usp_IU_CandidateRating]
-- =============================================
-- Author:		nikita
-- Create date: 06-10-2015
-- Description: Insert/update CandidateRating
-- 	Parameters	:	Exec [usp_IU_CandidateRating] 1,13,NULL,514514
-- =============================================
-- Add the parameters for the stored procedure here		
         @CandidateRatingID int=0
		,@CandidateID int=0
		,@SkillTypeID int=0
		,@SkillLevelID int=0
		,@Comment varchar(max)=NULL
		,@UserID int=0
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	declare @ID int=0
	
	if(@CandidateID<>0)
	begin
	if(@CandidateRatingID=0)
		begin
			if(@SkillTypeID!=0 and @SkillLevelID!=0 and  @UserID <> 0)		
				--insert
				begin
					INSERT INTO [dbo].[CandidateRating]
									( 
										CandidateID
										,SkillTypeID
										,SkillLevelID
										,Comment
										,UserID
										,CreatedDate
									)  
								VALUES 
									(            
									     @CandidateID
										,@SkillTypeID
										,@SkillLevelID
										,@Comment
										,@UserID
										,GETDATE()
									) 
					Set  @ID=SCOPE_IDENTITY()
				end
		end
	--update
	else
		begin
			if(@SkillTypeID!=0 and @SkillLevelID!=0 and @UserID<>0)		
				begin
					Update  [dbo].[CandidateRating] 
							SET 
								CandidateID =@CandidateID
								,SkillTypeID=@SkillTypeID
								,SkillLevelID=@SkillLevelID
								,Comment=@Comment
								,UserID=@UserID
								,CreatedDate=GETDATE()
						where CandidateRatingID=@CandidateRatingID	
				end
			else
				begin
					Delete [dbo].[CandidateRating] 
						where CandidateRatingID=@CandidateRatingID	
				end
			Set  @ID=@CandidateRatingID
		end
	
	end
	SELECT  @ID 
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

