CREATE PROCEDURE [Usp_ML_GetClientJobCollectionDetail]
/*
Author		: Sandip Patel
Created On	: 10/Mar/2021
Description	: Get job details
Parameters	: 
--EXEC [Usp_ML_GetClientJobCollectionDetail]
------------------------------------------------------------------------------------------
Changed History:
--------------------------------------------------------------------------------------------
Srno		UpdatedDate		UnpdatedBy				Desc
1			27-Jul-2023		Sandip Patel			Add Client IDs static values in Select statement. Requested by Neha yerpula
--------------------------------------------------------------------------------------------
*/ 
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
            
			--Select jc.jobCollectionID , jc.jobTitle, jc.JobDescription 
			--from  JobCollection jc WITH(NOLOCK)
			-- where  EXISTS (Select 1 from [dbo].[JobScrapingCompany] WITH(NOLOCK) where JobScrapingCompanyID
			-- in (2933,404,5846,2414,2080,2085,9489,4873,6404, 2120,7548, 8133, 9648,6)--,816,2397,8148,8745,11494,11502,11505,11508) 
			-- --OR JobScrapingCompanyID IN 
			-- --(	
			--	--	SELECT distinct CMSC.JobScrapingCompanyID 
			--	--	FROM ClientMaster CM WITH(NOLOCK)
			--	--	INNER JOIN ClientMaptoScrapingCompany CMSC WITH (NOLOCK) ON CM.clientid=CMSC.clientid 
			--	--	INNER JOIN SubscribeScore SC WITH (NOLOCK) ON SC.JobScrapingCompanyID=CMSC.JobScrapingCompanyID	
			--	--	WHERE CMSC.JobScrapingCompanyID IN  (SELECT JobScrapingCompanyID FROM [JobScrapingCompany] WHERE IsActive=1)
			--	--	AND CM.IsActive=1
			-- --      )
			-- AND Company = client)
			
			SELECT jc.jobCollectionID , jc.jobTitle, jc.JobDescription 
			 FROM  JobCollection jc WITH(NOLOCK)
			 WHERE  JobScrapingCompanyID IN 
				(	
					Select DISTINCT JobScrapingCompanyID from SubscribeScore where IsActive=1
					--and JobScrapingCompanyID = 2120
				)


             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

