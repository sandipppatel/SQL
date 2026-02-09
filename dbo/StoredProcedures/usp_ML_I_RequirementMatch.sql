CREATE PROCEDURE [usp_ML_I_RequirementMatch]
/*
-- =============================================
-- Author: Sandip Patel
-- Create date: 31/07/2020
-- Description: Insert into RequirementMatch Table.
-- EXEC usp_ML_I_RequirementMatch
-- =============================================
Select * from RequirementMatch Where RequirementID	 = 62357
DECLARE 
*/
@RequirementID	int = 0,
@JobID	VARCHAR(max) = '',
@Score	VARCHAR(max) = ''
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

             IF OBJECT_ID('tempdb..#Jobs') IS NOT NULL
			 BEGIN
				DROP TABLE #Jobs
			 END
		   SELECT ID, DATA INTO #Jobs FROM Split(@JobID,',');

             IF OBJECT_ID('tempdb..#Scores') IS NOT NULL
			 BEGIN
				DROP TABLE #Scores
			 END
		   SELECT ID, DATA INTO #Scores FROM Split(@Score,',');

		  
  

		    UPDATE RequirementMatch SET Score = x.Score, CreatedDate = Getdate()
		    FROM (
		    SELECT @RequirementID as RequirementID, CM.Data, Cast(SC.Data AS DECIMAL(5,2))as Score
			 FROM  #Jobs CM WITH(NOLOCK) 
				INNER JOIN #Scores SC WITH(NOLOCK) ON SC.Id = CM.Id
				)X
				Where X.Data = RequirementMatch.JobID and x.RequirementID = RequirementMatch.RequirementID  
				 


				------100 already - 100 top camdodate -- 20 commmon update 80 uncommon

				
		   INSERT INTO RequirementMatch(RequirementID, JobID, Score)
		   SELECT @RequirementID, CM.Data, Cast(SC.Data AS DECIMAL(5,2))
			 FROM  #Jobs CM WITH(NOLOCK) 
				INNER JOIN #Scores SC WITH(NOLOCK) ON SC.Id = CM.Id 
				Where NOT EXISTS(SELECT 1 FROM RequirementMatch  WITH(NOLOCK) WHERE 
				cm.Data = RequirementMatch.JobID and RequirementMatch.RequirementID  = @RequirementID)

		  

		   Select 1
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
	          EXEC dbo.uspErrorHandling;
			SELECT 0
         END CATCH;
     END;

GO

