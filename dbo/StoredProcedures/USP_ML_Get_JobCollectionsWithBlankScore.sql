CREATE PROCEDURE [USP_ML_Get_JobCollectionsWithBlankScore] 

/*
Author		 : Sandip Patel
Updated On	 : 14/04/2022
Description	 : Fetch those jobs whose score is not made.
Parameters	 : EXEC [dbo].[USP_ML_Get_JobCollectionsWithBlankScore]  10, 200
DECLARE 
*/

@StartRange int = 0,
@EndRange int = 0

AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             
			 DECLARE @JCMax int , @JCMin int
			 SELECT @JCMin = min(JobCollectionID) , @JCMax = Max(JobCollectionID) From  [dbo].[JobCollection] WITH(NOLOCK) 

			 ;WITH JColl as (
				Select ROW_NUMBER() OVER(Order by JC.JobCollectionID ASC) SrNo,  JC.[JobCollectionID]  
					from [dbo].[JobCollection] JC WITH(NOLOCK) 
						left JOIN JobCollectionScore jcs WITH(NOLOCK) 
							ON  JCS.jobCollectionId  = jc.jobCollectionId  where  
					   (JCS.PAI IS NULL OR JCS.PAI = 0) OR (JCS.LAI is NULL OR JCS.LAI = 0 )
					)
					SELECT jc1.[JobCollectionID], JobTitle, Location , ZipCode, JobDescription  
					FROM JColl cte inner join [dbo].[JobCollection] JC1 WITH(NOLOCK) ON JC1.[JobCollectionID] = cte.[JobCollectionID]
					 WHERE SrNo between @StartRange and @EndRange


             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

