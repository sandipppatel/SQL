CREATE PROCEDURE [Usp_ML_GetAllJobCollectionDetail]

/*
Author		: Sandip Patel
Created On	: 24/Apr/2021
Description	: Get job details
Parameters	: EXEC 	 [dbo].[Usp_ML_GetAllJobCollectionDetail] 1
*/ 
@PageNo   INT          = 1
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
            DECLARE @PageSize INT          = 200000, @firstRecord INT= 1, @Count INT= 0;
             SET @firstRecord = (@PageNo - 1) * @PageSize;

			Select  jc.jobCollectionID , jc.jobTitle, jc.JobDescription 
			from  JobCollection jc 
			 --where 
			 -- NOT EXISTS(Select 1 from JobCollectionScore s1 WITH(NOLOCK) where s1.JobCollectionID = jc.JobCollectionID 
				--		AND S1.ScoreDate between CAST(getdate()-1 as DATE) and CAST(getdate() as DATE))
				
				Order by jc.jobCollectionID DESC
						OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY	

			 
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

