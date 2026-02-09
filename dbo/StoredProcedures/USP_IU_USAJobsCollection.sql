CREATE   PROCEDURE [dbo].[USP_IU_USAJobsCollection]
-- =============================================       
-- Author      : Sunil Jadhav       
-- Create date : 26-09-2025       
-- Description : Insert/Update USAJobs JobCollection (Batch process from DEJobScrapedCollection)      
-- =============================================       
/*  
Change History  
Srno    Updated date         User            DESC  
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
            SELECT DISTINCT organization_name, 1, GETDATE()
            FROM [dbo].[usajobs_jobs] U WITH (NOLOCK)
            WHERE organization_name IS NOT NULL
			  AND Status like '%Active%'
              AND NOT EXISTS (
                    SELECT 1 
                    FROM JobScrapingCompany JSC WITH (NOLOCK) 
                    WHERE JSC.Company = U.organization_name
                      );

			IF OBJECT_ID ('tempDB..#TempUSAJobs' )IS NOT NULL
				BEGIN
				   DROP TABLE #TempUSAJobs
				END

CREATE TABLE #TempUSAJobs (TempUSAJobsID INT PRIMARY KEY IDENTITY (1,1), ID INT )
INSERT INTO #TempUSAJobs (ID)
SELECT ID 
FROM [dbo].[usajobs_jobs]  U
WHERE status like '%Active%'
AND organization_name IS NOT NULL
ORDER BY ID ASC

	 SELECT @MinID = MIN(TempUSAJobsID),
               @MaxID = MAX(TempUSAJobsID)
         FROM #TempUSAJobs;

        SET @BatchStart = @MinID;

 WHILE @BatchStart IS NOT NULL AND @BatchStart <= @MaxID
    
	BEGIN
            SET @BatchEnd = @BatchStart + @BatchSize - 1;

-- 2. Update existing JobCollection
 IF EXISTS (SELECT 1 FROM [dbo].[usajobs_jobs] U
               INNER JOIN JobCollection JC WITH (NOLOCK)
                      ON U.position_id=JC.OtherJobsUniqueID AND JC.JobCollectionSourceID=3
				  INNER JOIN #TempUSAJobs TJ ON TJ.ID=U.ID
            WHERE  TJ.TempUSAJobsID BETWEEN @BatchStart AND @BatchEnd)
BEGIN
           UPDATE JC
            SET JC.UpdatedDate     = GETDATE(),
                JC.IsActive        = 1,
                JC.JobDescription  = u.job_summary,
                JC.JVID            = u.apply_uri,
                JC.[Location]      = u.position_location_display,
                JC.JobTitle        = u.position_title,
                JC.ExpirationDate  = DATEADD(DAY, 1, CAST(GETDATE() AS DATETIME)),
				JC.JobStatus       = 1
            FROM [dbo].[usajobs_jobs] u WITH (NOLOCK)
	         INNER JOIN #TempUSAJobs TJ ON TJ.ID=U.ID
			 INNER JOIN JobCollection JC WITH (NOLOCK) ON U.position_id=JC.OtherJobsUniqueID AND JC.JobCollectionSourceID=3
            WHERE TJ.TempUSAJobsID BETWEEN @BatchStart AND @BatchEnd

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
        u.organization_name,
        u.position_title,
        'USAJobs' AS Source,
        u.position_location_display,
		U.location_zipcode,
        u.job_summary,----CONCAT(ISNULL(u.job_summary, ''), ' ', ISNULL(u.major_duties, ''), ' ', ISNULL(u.education, '')),
        1,
        GETDATE(),
        NULL,
        u.apply_uri,
		DATEADD(DAY, 1, CAST(GETDATE() AS DATETIME)),
        JSC.JobScrapingCompanyID,
        NULL,
        u.Scraped_at,
		1,
		3,--USAJobs
		U.position_id,
		x.CityID,
		X.StateID,
		X.CountryID
    FROM [dbo].[usajobs_jobs] u WITH (NOLOCK)
	INNER JOIN #TempUSAJobs TJ ON TJ.ID=U.ID
	INNER JOIN (SELECT Company,JobScrapingCompanyID,
	           ROW_NUMBER () OVER (PARTITION BY Company ORDER BY JobScrapingCompanyID ASC ) AS RN
	           FROM JobScrapingCompany WITH (NOLOCK)
			 )JSC ON JSC.Company=U.organization_name AND JSC.RN=1    
    INNER JOIN (SELECT CM.CityID,SM.StateID, Sm.CountryID,CityName ,SM.StateShortName
	                   FROM CityMaster Cm WITH (NOLOCK)
				INNER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID=Cm.StateID AND SM.CountryID=1
				INNER Join CountryMaster Com WITH (NOLOCK)  ON Com.CountryID=Sm.CountryID
				) x ON x.CityName=U.City AND x.StateShortName=U.state
    WHERE U.status LIKE'%Active%' -- Only insert if doesn't exist
        AND NOT EXISTS (SELECT 1 FROM JobCollection WITH (NOLOCK) 
	                    WHERE OtherJobsUniqueID=U.position_id AND JobCollectionSourceID=3 )
        AND TJ.TempUSAJobsID BETWEEN @BatchStart AND @BatchEnd
        AND U.organization_name IS NOT NULL
              AND  EXISTS (
                    SELECT 1 
                    FROM JobScrapingCompany JSC WITH (NOLOCK) 
                    WHERE JSC.Company = u.organization_name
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

