
-- ============================================
-- SYNC FROM ADZUNA_JOBS TABLE
-- ============================================

CREATE   PROCEDURE [dbo].[USP_IU_AdzunaJobsCollection]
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
            SELECT DISTINCT company_name, 1, GETDATE()
            FROM [dbo].[adzuna_jobs] U WITH (NOLOCK)
            WHERE company_name IS NOT NULL
			  AND Status like '%Active%'
              AND NOT EXISTS (
                    SELECT 1 
                    FROM JobScrapingCompany JSC WITH (NOLOCK) 
                    WHERE JSC.Company = U.company_name
              );

			IF OBJECT_ID('tempdb..#TempadzunaJobs') IS NOT NULL
             BEGIN
                 DROP TABLE #TempadzunaJobs;
             END

CREATE TABLE #TempadzunaJobs (TempadzunajobsID INT PRIMARY KEY IDENTITY (1,1), ID INT )
INSERT INTO #TempadzunaJobs (ID)
   SELECT ID 
   FROM [dbo].[adzuna_jobs] U WITH (NOLOCK) 
   WHERE status like '%Active%'
       AND company_name IS NOT NULL
	  
	   ORDER BY ID ASC

	 SELECT @MinID = MIN(TempadzunajobsID),
               @MaxID = MAX(TempadzunajobsID)
         FROM #TempAdzunaJobs;

        SET @BatchStart = @MinID;

 WHILE @BatchStart IS NOT NULL AND @BatchStart <= @MaxID
    
	BEGIN
            SET @BatchEnd = @BatchStart + @BatchSize - 1;

IF EXISTS (SELECT 1 FROM [dbo].[adzuna_jobs] U
               INNER JOIN JobCollection JC WITH (NOLOCK)
                      ON U.Job_ID=JC.OtherJobsUniqueID AND JC.JobCollectionSourceID=4
				  INNER JOIN #TempadzunaJobs TJ ON TJ.ID=U.ID
            WHERE  TJ.TempadzunaJobsID BETWEEN @BatchStart AND @BatchEnd)
BEGIN
           UPDATE JC
            SET JC.UpdatedDate     = GETDATE(),
                JC.IsActive        = 1,
                JC.JobDescription  = U.description,
                JC.JVID            = u.redirect_url,
                JC.[Location]      = u.location_display_name,
                JC.JobTitle        = u.title,
                JC.ExpirationDate  = DATEADD(DAY, 1, CAST(GETDATE() AS DATETIME)),
				JC.JobStatus       = 1
            FROM [dbo].[adzuna_jobs] u WITH (NOLOCK)
	         INNER JOIN #TempadzunaJobs TJ ON TJ.ID=U.ID
			 INNER JOIN JobCollection JC WITH (NOLOCK) ON JC.OtherJobsUniqueID=U.Job_ID AND Jc.JobCollectionSourceID=4 
             WHERE TJ.TempadzunaJobsID BETWEEN @BatchStart AND @BatchEnd

END

     ----Insert new records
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
        U.company_name,
        U.title,
        'Adzuna',
        U.location_display_name,
		U.location_zipcode,
        U.description,
        1,
        GETDATE(),
        NULL,
        U.redirect_url,
		DATEADD(DAY, 1, CAST(GETDATE() AS DATETIME)),
        JSC.JobScrapingCompanyID,
        NULL,
        U.Scraped_at,
		1,
		4,--adzuna Jobs 
		U.Job_ID,
		x.CityID,
		x.StateID,
		x.CountryID
    FROM [dbo].[adzuna_jobs] U WITH (NOLOCK)
    INNER JOIN #TempadzunaJobs TJ ON TJ.ID=U.ID
	INNER JOIN (SELECT Company,JobScrapingCompanyID,
	           ROW_NUMBER () OVER (PARTITION BY Company ORDER BY JobScrapingCompanyID ASC ) AS RN
	           FROM JobScrapingCompany WITH (NOLOCK)
			 )JSC ON JSC.Company=U.company_name AND JSC.RN=1   
	INNER JOIN (SELECT CM.CityID,SM.StateID, Sm.CountryID,CityName ,SM.StateShortName
	                   FROM CityMaster Cm WITH (NOLOCK)
				INNER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID=Cm.StateID AND SM.CountryID=1
				INNER Join CountryMaster Com WITH (NOLOCK)  ON Com.CountryID=Sm.CountryID
				) x ON x.CityName=U.City AND x.StateShortName=U.state
    WHERE U.status LIKE'%Active%' -- Only insert if doesn't exist
        AND NOT EXISTS (SELECT 1 FROM JobCollection WITH (NOLOCK) 
	                         WHERE OtherJobsUniqueID=U.Job_ID AND JobCollectionSourceID=4 )
        AND TJ.TempadzunajobsID BETWEEN @BatchStart AND @BatchEnd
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

