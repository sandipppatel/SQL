
-- ============================================
-- SYNC FROM THEMUSE_JOBS TABLE
-- ============================================

CREATE   PROCEDURE [dbo].[USP_IU_ThemuseJobsCollection]
-- =============================================       
-- Author      : Sunil Jadhav       
-- Create date : 26-09-2025       
-- Description : Insert/Update USAJobs JobCollection (Batch process from DEJobScrapedCollection)      
-- =============================================       
/*  
Change History  
Srno   Updated date   User            DESC  

*/
AS
BEGIN
   BEGIN TRY 
    SET NOCOUNT ON;
   DECLARE @BatchSize INT = 20000,
                @MinID BIGINT=0,
                @MaxID BIGINT=0,
                @BatchStart BIGINT,
                @BatchEnd BIGINT;

INSERT INTO JobScrapingCompany (Company, IsActive, DateUpdated)
            SELECT DISTINCT Company_name, 1, GETDATE()
            FROM [dbo].[themuse_jobs] U WITH (NOLOCK)
            WHERE Company_name IS NOT NULL
			  AND Status like '%Active%'
              AND  EXISTS (
                    SELECT 1 
                    FROM JobScrapingCompany  WITH (NOLOCK) 
                    WHERE  LTRIM(RTRIM(Company))= LTRIM(RTRIM(U.Company_name))
              );

			IF OBJECT_ID ('tempDB..#TempthemuseJobs' )IS NOT NULL
				BEGIN
				   DROP TABLE #TempthemuseJobs
				END

CREATE TABLE #TempthemuseJobs (TempthemuseJobsID INT PRIMARY KEY IDENTITY (1,1), ID INT )
INSERT INTO #TempthemuseJobs (ID)
SELECT ID 
FROM [dbo].[themuse_jobs] U
WHERE status like '%Active%'
AND Company_name Is NOT NULL
ORDER BY ID ASC


	 SELECT @MinID = MIN(TempthemuseJobsID),
               @MaxID = MAX(TempthemuseJobsID)
         FROM #TempthemuseJobs;

        SET @BatchStart = @MinID;

 WHILE @BatchStart IS NOT NULL AND @BatchStart <= @MaxID
    
	BEGIN
            SET @BatchEnd = @BatchStart + @BatchSize - 1;

    IF EXISTS (SELECT 1 FROM DBo.themuse_jobs U WITH (NOLOCK)
           INNER JOIN #TempthemuseJobs TJ ON TJ.ID=U.ID
			 INNER JOIN JobCollection JC WITH (NOLOCK) ON JC.OtherJobsUniqueID=U.Job_ID AND JobCollectionSourceID=6 
            WHERE  TJ.TempthemusejobsID BETWEEN @BatchStart AND @BatchEnd)
BEGIN
           UPDATE JC
            SET JC.UpdatedDate     = GETDATE(),
                JC.IsActive        = 1,
                JC.JobDescription  = U.contents,
                JC.JVID            = u.refs_landing_page,
                JC.[Location]      = u.locations,
                JC.JobTitle        = u.Name,
                JC.ExpirationDate  = DATEADD(DAY, 1, CAST(GETDATE() AS DATETIME)),
				JC.JobStatus       = 1
            FROM DBo.themuse_jobs U WITH (NOLOCK)
             INNER JOIN #TempthemuseJobs TJ ON TJ.ID=U.ID
			 INNER JOIN JobCollection JC WITH (NOLOCK) ON JC.OtherJobsUniqueID=U.Job_ID AND JC.JobCollectionSourceID=6
             WHERE TJ.TempthemusejobsID BETWEEN @BatchStart AND @BatchEnd

END

     INSERT INTO [dbo].[JobCollection] (
        Client,
        JobTitle,
        Source,
        Location,
		ZipCode,
        JobDescription,
        IsActive,
        CreatedDate,
        IsExpired,
        JVID,
        ExpirationDate,
        JobScrapingCompanyID,
        LinkID,
        JobScrapedDate,
		JobStatus,
		JobCollectionSourceID,
		OtherJobsUniqueID,
		CityID,
		StateID,
		CountryID
         )
    SELECT  
	    U.company_Name,
        U.Name,
        'Themuse',
        U.locations,
		U.location_zipcode,--Not There In table 
        U.contents,
        1,
        GETDATE(),
        NULL,
        U.refs_landing_page,
		DATEADD(DAY, 1, CAST(GETDATE() AS DATETIME)),
        JSC.JobScrapingCompanyID,
        NULL,
        U.Scraped_at,
		1,
		6,--themuse Jobs 
		U.Job_ID,
		x.CityID,
		x.StateID,
		x.CountryID 
	from DBo.themuse_jobs U WITH (NOLOCK)
    INNER JOIN #TempthemuseJobs TJ ON TJ.ID=U.ID
	INNER JOIN (SELECT Company,JobScrapingCompanyID,
	           ROW_NUMBER () OVER (PARTITION BY Company ORDER BY JobScrapingCompanyID ASC ) AS RN
	           FROM JobScrapingCompany WITH (NOLOCK)
			 )JSC ON JSC.Company=U.company_name AND JSC.RN=1   
	INNER JOIN (SELECT CM.CityID,SM.StateID, Sm.CountryID,CityName ,SM.StateShortName
	                   FROM CityMaster Cm WITH (NOLOCK)
				INNER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID=Cm.StateID AND SM.CountryID=1
				INNER Join CountryMaster Com WITH (NOLOCK)  ON Com.CountryID=Sm.CountryID
				) x ON x.CityName=U.City AND x.StateShortName=U.state--U.city is not there in table 
    WHERE U.status LIKE'%Active%' -- Only insert if doesn't exist
        AND NOT EXISTS (SELECT 1 FROM JobCollection WITH (NOLOCK) 
	                         WHERE OtherJobsUniqueID=U.Job_ID AND JobCollectionSourceID=6 )
        AND TJ.TempthemusejobsID BETWEEN @BatchStart AND @BatchEnd
        AND U.Company_name IS NOT NULL
              AND EXISTS (
                     SELECT 1 
                       FROM JobScrapingCompany JSC WITH (NOLOCK) 
                        WHERE JSC.Company = u.Company_name
                     ); 
    
SET @BatchStart = @BatchEnd + 1;
        END
    SET NOCOUNT OFF;      
    END TRY       
    BEGIN CATCH       
        EXEC dbo.Usperrorhandling;  
    END CATCH; 
    END;

GO

