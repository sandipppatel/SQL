

CREATE PROCEDURE [USP_AI_I_JobCollectionExperience] 

/*
Author		 : Sandip Patel
Updated On	 : 14/04/2022
Description	 : Save the JobCollection Experience data
Parameters	 : EXEC [dbo].[USP_AI_I_JobCollectionExperience] 
						@JobCollectionID = 151212
						,@MinExperience ='50'
						,@MaxExperience = '120'
						,@ExperienceSourceText ='ExperienceSourceText'
						,@SourceID  = 1

Changed History 
--=====================================================================================================
SrNo	Date		Updated By			Reason for change										Requested By 
1		05-05-2022	Sandip Patel		Required to increase langth of ExperienceSourceText		Mehul

DECLARE 

*/
@JobCollectionID int
,@MinExperience varchar(10)
,@MaxExperience varchar(10)
,@ExperienceSourceText varchar(4000)
,@SourceID int
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
              
			  
			INSERT INTO [dbo].[JobCollectionExperience]
					   ([JobCollectionID]
					   ,[MinExperience]
					   ,[MaxExperience]
					   ,[ExperienceSourceText]
					   ,[SourceID])
				 VALUES
					   (@JobCollectionID 
					   ,@MinExperience
					   ,@MaxExperience
					   ,@ExperienceSourceText
					   ,@SourceID)

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

