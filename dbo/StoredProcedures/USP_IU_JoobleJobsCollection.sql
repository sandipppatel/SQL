
-- ============================================
-- SYNC FROM JOOBLE_JOBS TABLE
-- ============================================

CREATE   PROCEDURE [dbo].[USP_IU_JoobleJobsCollection]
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
            SELECT DISTINCT Company, 1, GETDATE()
            FROM [dbo].[jooble_jobs] U WITH (NOLOCK)
            WHERE u.Company IS NOT NULL
			  AND Status like '%Active%'
              AND NOT EXISTS (
                    SELECT 1 
                    FROM JobScrapingCompany JSC WITH (NOLOCK) 
                    WHERE JSC.Company = U.Company
              );

			IF OBJECT_ID ('tempDB..#TempjoobleJobs' )IS NOT NULL
				BEGIN
				   DROP TABLE #TempjoobleJobs
				END

CREATE TABLE #TempjoobleJobs (TempjoobleJobsID INT PRIMARY KEY IDENTITY (1,1), ID INT )
INSERT INTO #TempjoobleJobs (ID)
SELECT ID 
FROM [dbo].[jooble_jobs] U
WHERE status like '%Active%'
AND Company Is NOT NULL
ORDER BY ID ASC

	 SELECT @MinID = MIN(TempjoobleJobsID),
               @MaxID = MAX(TempjoobleJobsID)
         FROM #TempjoobleJobs;

        SET @BatchStart = @MinID;

 WHILE @BatchStart IS NOT NULL AND @BatchStart <= @MaxID
    
	BEGIN
            SET @BatchEnd = @BatchStart + @BatchSize - 1;

IF EXISTS (SELECT 1 FROM DBo.jooble_jobs U WITH (NOLOCK)
              INNER JOIN #TempJoobleJobs TJ ON TJ.ID=U.ID
			  INNER JOIN JobCollection JC WITH (NOLOCK) ON JC.OtherJobsUniqueID=U.Job_ID AND JobCollectionSourceID=5 
            WHERE  TJ.TempJooblejobsID BETWEEN @BatchStart AND @BatchEnd)
BEGIN
           UPDATE JC
            SET JC.UpdatedDate     = GETDATE(),
                JC.IsActive        = 1,
                JC.JobDescription  = U.Snippet,
                JC.JVID            = u.Link,
                JC.[Location]      = u.location,
                JC.JobTitle        = u.title,
                JC.ExpirationDate  = DATEADD(DAY, 1, CAST(GETDATE() AS DATETIME)),
				JC.JobStatus       = 1
            FROM DBo.jooble_jobs U WITH (NOLOCK)
              INNER JOIN #TempJoobleJobs TJ ON TJ.ID=U.ID
			 INNER JOIN JobCollection JC WITH (NOLOCK) ON JC.OtherJobsUniqueID=U.Job_ID AND JC.JobCollectionSourceID=5 
             WHERE TJ.TempJooblejobsID BETWEEN @BatchStart AND @BatchEnd

END
     -- Insert new records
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
	    U.company,
        U.title,
        'Jooble',
        U.location,
		U.location_zipcode,--Not There In table 
        U.Snippet,
        1,
        GETDATE(),
        NULL,
        U.Link,
		DATEADD(DAY, 1, CAST(GETDATE() AS DATETIME)),
        JSC.JobScrapingCompanyID,
        NULL,
        U.Scraped_at,
		1,
		5,--Jooble Jobs 
		U.Job_ID,
		x.CityID,
		x.StateID,
		x.CountryID 
	from DBo.jooble_jobs U WITH (NOLOCK)
    INNER JOIN #TempJoobleJobs TJ ON TJ.ID=U.ID
	INNER JOIN (SELECT Company,JobScrapingCompanyID,
	           ROW_NUMBER () OVER (PARTITION BY Company ORDER BY JobScrapingCompanyID ASC ) AS RN
	           FROM JobScrapingCompany WITH (NOLOCK)
			 )JSC ON JSC.Company=U.company AND JSC.RN=1  
	INNER JOIN (SELECT CM.CityID,SM.StateID, Sm.CountryID,CityName ,SM.StateShortName
	                   FROM CityMaster Cm WITH (NOLOCK)
				INNER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID=Cm.StateID AND SM.CountryID=1
				INNER Join CountryMaster Com WITH (NOLOCK)  ON Com.CountryID=Sm.CountryID
				) x ON x.CityName=U.City AND x.StateShortName=U.state
    WHERE U.status LIKE'%Active%' -- Only insert if doesn't exist
        AND NOT EXISTS (SELECT 1 FROM JobCollection WITH (NOLOCK) 
	                         WHERE OtherJobsUniqueID=U.Job_ID AND JobCollectionSourceID=5 )
        AND TJ.TempJooblejobsID BETWEEN @BatchStart AND @BatchEnd
        AND U.Company IS NOT NULL
              AND EXISTS (
                     SELECT 1 
                       FROM JobScrapingCompany JSC WITH (NOLOCK) 
                        WHERE JSC.Company = u.Company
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

