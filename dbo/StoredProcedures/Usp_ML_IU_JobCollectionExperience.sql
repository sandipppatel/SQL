CREATE PROCEDURE [Usp_ML_IU_JobCollectionExperience]
/*
-- =============================================
-- Author			: <Sandip Patel>
-- Created date		: <15-02-2022>
-- Description		: 
-- =============================================
Changed History 
--=====================================================================================================
SrNo	Date		Updated By			Reason for change										Requested By 
1		05-05-2022	Sandip Patel		Required to increase langth of ExperienceSourceText		Mehul

*/
		  
			@JobCollectionID int	= 0	
           ,@MinExperience varchar(10) = null
           ,@MaxExperience varchar(10) = null
           ,@ExperienceSourceText varbinary(400) = null
		   ,@SourceID  int  = 0 
		 
				 
AS 
BEGIN
	BEGIN TRY
		BEGIN
		 

			 IF (NOT EXISTS (SELECT 1 FROM [JobCollectionExperience] WITH (NOLOCK) WHERE JobCollectionID = @JobCollectionID )) 
				BEGIN
								 
											
									INSERT INTO [dbo].[JobCollectionExperience]
											   ([JobCollectionID]
											   ,[MinExperience]
											   ,[MaxExperience]
											   ,[ExperienceSourceText],[SourceID])
										 VALUES
											   (@JobCollectionID
											   ,@MinExperience
											   ,@MaxExperience
											   ,@ExperienceSourceText, @SourceID)
						 
									 					

						
						END
			ELSE  
				BEGIN
				     
						UPDATE [dbo].[JobCollectionExperience]
								SET  [MinExperience]  = @MinExperience,
									 [MaxExperience] = @MaxExperience,
									 [ExperienceSourceText] = @ExperienceSourceText,
									 [SourceID] = @SourceID 
								WHERE [JobCollectionID] = @JobCollectionID
				END
					
		END


END TRY


BEGIN CATCH
	IF @@TRANCOUNT > 0
	EXEC uspErrorHandling
END CATCH

END

GO

