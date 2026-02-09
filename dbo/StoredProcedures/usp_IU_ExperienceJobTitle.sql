CREATE PROCEDURE [usp_IU_ExperienceJobTitle]
-- =============================================
-- Author		: Nikita
-- Create date	: 07-10-2015
-- Description	: Insert/update ExperienceJobTitle
-- Parameters	: Exec [usp_IU_ExperienceJobTitle] 1,1,360596
-- =============================================
-- Add the parameters for the stored procedure here		
       @JobTitleID int=0
	  ,@JobTitleText  VARCHAR(200)=NULL
	  ,@ExperienceJobTitleID int=0
	  ,@ExperienceDetailID int=0
AS
BEGIN
	BEGIN TRY
	
	SET NOCOUNT ON;
	DECLARE @ID INT=0
	
	IF(@ExperienceDetailID!=0)
	BEGIN
		IF(@ExperienceJobTitleID=0)
			BEGIN
			IF(@JobTitleText IS NOT NULL AND @JobTitleText<>'')
				BEGIN
					SELECT TOP 1 @JobTitleID=JobTitleID FROM JobTitleMaster  WITH(NOLOCK)  WHERE JobTitleText=RTRIM(LTRIM(@JobTitleText))
				END



				IF(@JobTitleID!=0)		
					--insert
					BEGIN
					INSERT INTO [dbo].[ExperienceJobTitle]
									( 
									   JobTitleID
									   ,ExperienceDetailID
									)  
								VALUES 
									(            
									   @JobTitleID
									  ,@ExperienceDetailID
									) 
					Set  @ID = IDENT_CURRENT('ExperienceJobTitle')
					END
				 
			END
		--update
		ELSE
			BEGIN
				IF(@JobTitleText IS NOT NULL AND @JobTitleText<>'')
					BEGIN
						SELECT TOP 1 @JobTitleID=JobTitleID FROM JobTitleMaster WITH(NOLOCK) WHERE JobTitleText=RTRIM(LTRIM(@JobTitleText))
					END
				IF(@JobTitleID!=0)	
					BEGIN
					UPDATE  [dbo].[ExperienceJobTitle] 
							SET 
							 JobTitleID=@JobTitleID
							,ExperienceDetailID=@ExperienceDetailID           
						WHERE ExperienceJobTitleID=@ExperienceJobTitleID	
					SET  @ID=@ExperienceJobTitleID
				END
				ELSE
					BEGIN
					DELETE [dbo].[ExperienceJobTitle] 
						WHERE ExperienceJobTitleID=@ExperienceJobTitleID	
				END
			END	
	END
	SELECT  @ID 
     
	END TRY       
	BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

