

CREATE PROCEDURE [Beta_usp_IU_Candidate_ExperienceDetail]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 21-10-2017
-- Description	: Insert/update ExperienceDetail
-- Parameters	: Exec [usp_IU_Candidate_ExperienceDetail] 7.00,1.00,NULL,294891,1
-- =============================================
-- Add the parameters for the stored procedure here		
	   @TotalYears NUMERIC(5,2)=NULL
	  ,@USExperience NUMERIC(5,2)=NULL
	  ,@Notes VARCHAR(MAX)=NULL
	  ,@ExperiencesID INT=0
	  ,@ExperienceDetailID INT=0
	  ,@CompanyID TINYINT=NULL
	  ,@ID INT OUTPUT
AS
BEGIN
	BEGIN TRY
	
	IF (@ExperienceDetailID IS NULL OR @ExperienceDetailID=0)
		BEGIN
			SELECT @ExperienceDetailID=ExperienceDetailID FROM ExperienceDetail WITH(NOLOCK)
				WHERE ExperiencesID=@ExperiencesID
		END

	SET NOCOUNT ON;
	IF(@ExperiencesID!=0)
		 BEGIN
			IF(@ExperienceDetailID=0)
				BEGIN
					INSERT INTO [dbo].[ExperienceDetail]
					(TotalYears
					,USExperience
					,Notes
					,ExperiencesID
					,CompanyID
					)  
					VALUES 
					(@TotalYears
					,@USExperience
					,RTRIM(LTRIM(@Notes))
					,@ExperiencesID
					,@CompanyID
					 ) 
					SET  @ID=IDENT_CURRENT('ExperienceDetail')
				END
			ELSE --update
				BEGIN
					Update  [dbo].[ExperienceDetail] 
					SET TotalYears	= @TotalYears
						,USExperience =@USExperience
						,Notes =RTRIM(LTRIM(@Notes))
						,ExperiencesID =@ExperiencesID 
						,CompanyID=@CompanyID
					 WHERE ExperienceDetailID=@ExperienceDetailID
					
					 SET  @ID=@ExperienceDetailID
				END
		END
	SELECT  @ID      
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

