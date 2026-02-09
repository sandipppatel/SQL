CREATE PROCEDURE [usp_IU_ExperienceDetail]
-- =============================================
-- Author		: Nikita
-- Create date	: 06-10-2015
-- Description	: Insert/update ExperienceDetail
-- Parameters	: Exec [usp_IU_ExperienceDetail] 7.00,1.00,NULL,294891,1
-- =============================================
-- Change History
-- Sr.No         Name              Date                   change													Reason
-- 1)     Anugrah Shrivastava  28 Dec 2022      Added IF condition to set @@ExperienceDetailID     @ExperienceDetailID was 0 if not passed in parameter
-- 2)     Anugrah Shrivastava  22 August 2023   Added ISNULL condition in UPDATE query            Will update only those parameters which are passed
-- Add the parameters for the stored procedure here		
	   @TotalYears Numeric(5,2)=NULL
	  ,@USExperience Numeric(5,2)=NULL
	  ,@Notes VARCHAR(max)=NULL
	  ,@ExperiencesID int=0
	  ,@ExperienceDetailID int=0
	  ,@ID int output
AS
BEGIN
	BEGIN TRY
	
	SET NOCOUNT ON;
	
	
	IF(@ExperiencesID!=0)
	 BEGIN
		
		IF(@ExperienceDetailID=0)
		BEGIN
			SET @ExperienceDetailID = (SELECT ExperienceDetailID FROM ExperienceDetail WITH(NOLOCK) WHERE ExperiencesID =@ExperiencesID)
		END
		
		IF(@ExperienceDetailID=0 or @ExperienceDetailID is NULL )
		--insert
			BEGIN
				INSERT INTO [dbo].[ExperienceDetail]
					  ( 
						 TotalYears
						,USExperience
						,Notes
						,ExperiencesID
					  )  
				 VALUES 
					  (            
						 @TotalYears
						,@USExperience
						,RTRIM(LTRIM(@Notes))
						,@ExperiencesID
					  ) 
				Set  @ID=IDENT_CURRENT('ExperienceDetail')
			END
		ELSE --update
			BEGIN
				 Update  [dbo].[ExperienceDetail] 
				 SET 
					 TotalYears	= ISNULL(@TotalYears, TotalYears)
					,USExperience =ISNULL(@USExperience, USExperience)
					,Notes =ISNULL(RTRIM(LTRIM(@Notes)), Notes)
					,ExperiencesID = ISNULL(@ExperiencesID, ExperiencesID)     
					  where ExperienceDetailID=@ExperienceDetailID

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

