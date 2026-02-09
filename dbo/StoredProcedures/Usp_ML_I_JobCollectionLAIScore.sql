CREATE PROCEDURE [Usp_ML_I_JobCollectionLAIScore] 

/*
Author		: Sandip PAtel.
Updated On	: 10/Jan/2020
Description	: SET Zipcode Wise LAI Score to the JobcolectionScore Table. 
Parameters	: 
*/

@LAIScore DECIMAL(5, 2)  = 0.00,
@zipcode  VARCHAR(15)   = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

		   
			 UPDATE JCS set JCS.LAI = @LAIScore, ScoreDate = Getdate()
                    FROM JobCollectionScore AS JCS WITH (nolock)
				    INNER JOIN JobCollection AS JC  WITH(NOLOCK) ON JC.JobCollectionID =JCS.JobCollectionID						
				 WHERE JC.ZipCode = @zipcode


             INSERT INTO JobCollectionScore
             (JobCollectionID,
              LAI,
			  ScoreDate
             )	 
                    SELECT JC.JobCollectionID,
                           @LAIScore,
						   Getdate()
                    FROM JobCollection AS JC WITH (nolock)
                    WHERE ZipCode = @zipcode
				AND NOT EXISTS(SELECT 1 from JobCollectionScore JCS WITH(NOLOCK) Where JC.JobCollectionID =JCS.JobCollectionID);




             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

