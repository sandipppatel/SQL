
CREATE PROCEDURE [dbo].[Usp_AI_IU_DEJobCollection]       
-- =============================================       
-- Author      : Sunil Jadhav       
-- Create date : 11-09-2025       
-- Description : Insert/Update DE JobCollection (Batch process from DEJobScrapedCollection)      
-- =============================================       
/*  
Change History  
Srno   Updated date   User            DESC  
1      11-Sep-2025    Sandip Patel    Add Update logic for DE jobs and Split SOCC Code for ONET ID  
2      15-Sep-2025    Sunil Jadhav    Add where condition to avoid null Client for Error Handling   
3      15-Sep-2025    Sandip Patel    Change Logic for Update and Insert jobs  
4      15-Sep-2025    Sunil Jadhav    Replace TVP with DEJobScrapedCollection table; Batch process 50k  
5      25 Sept 2025   Sunil Jadhav    Enhancement for ONET ID NULL value Skip
6      30 Seot 2025   Sunil Jadhav    Added City ,State,Country and JobCollectionSourceID
7      27 Oct 2025    Sunil Jadhav    Added CityName ,StateName,StateShortName 
8      03 Dec 2025    Sunil Jadhav    Added CountryID As 1
*/  
AS       
BEGIN          
    BEGIN TRY       
        SET NOCOUNT ON;    

        DECLARE @BatchSize INT = 50000,
                @MinID BIGINT=0,
                @MaxID BIGINT=0,
                @BatchStart BIGINT,
                @BatchEnd BIGINT;

      -- 1. Insert into JobScrapingCompany (new clients only)
            INSERT INTO JobScrapingCompany (Company, IsActive, DateUpdated)
            SELECT DISTINCT DE.Client, 1, GETDATE()
            FROM DEJobScrapedCollection DE
            WHERE  DE.Client IS NOT NULL
              AND NOT EXISTS (
                    SELECT 1 
                    FROM JobScrapingCompany JSC WITH (NOLOCK) 
                    WHERE Rtrim(LTRIM (JSC.Company)) = DE.Client AND IsActive=1
              );

        -- Assuming DEJobScrapedCollection has an identity (or unique) key DEJobScrapedID
        SELECT @MinID = MIN(DEJobCollection),
               @MaxID = MAX(DEJobCollection)
        FROM DEJobScrapedCollection;

        SET @BatchStart = @MinID;

      WHILE @BatchStart IS NOT NULL AND @BatchStart <= @MaxID
        BEGIN
            SET @BatchEnd = @BatchStart + @BatchSize - 1;

--SELECT @BatchStart 

-- 2. Update existing JobCollection
 IF EXISTS (SELECT 1 FROM DEJobScrapedCollection DE
            INNER JOIN JobCollection JC WITH (NOLOCK)
                 ON JC.DEUniqueID = DE.DEUniqueID
            WHERE DE.DEJobCollection BETWEEN @BatchStart AND @BatchEnd)
BEGIN

            UPDATE JC
            SET JC.UpdatedDate     = GETDATE(),
                JC.IsActive        = 1,
                JC.JobDescription  = DE.JobDescription,
                JC.JVID            = DE.JVID,
                JC.[Location]      = DE.[Location],
                JC.JobTitle        = DE.JobTitle,
                JC.ExpirationDate  = DATEADD(DAY, 1, CAST(GETDATE() AS DATETIME)),
				JC.JobStatus       = 1
            FROM DEJobScrapedCollection DE
            INNER JOIN JobCollection JC WITH (NOLOCK)
                 ON JC.DEUniqueID = DE.DEUniqueID
            WHERE DE.DEJobCollection BETWEEN @BatchStart AND @BatchEnd;
END
       
	   -- 3. Insert new rows into JobCollections



            INSERT INTO JobCollection(
                Client, JobTitle, Source, Location, ZipCode, JobDescription,
                IsActive, IsExpired, JVID, ExpirationDate, JobScrapingCompanyID,
                CreatedDate, DEUniqueID, JobScrapedDate, JobStatus,JobCollectionSourceID,CityID ,StateID ,CountryID ,
               CityName,StateName,StateShortName
            )
            SELECT 
                DE.Client,
                DE.JobTitle,
                'Direct Employer',
                DE.Location,
                DE.ZipCode,
                DE.JobDescription,
                1,
                NULL,
                DE.JVID,
                DATEADD(DAY, 1, CAST(GETDATE() AS DATETIME)),
                JSC.JobScrapingCompanyID,
                GETDATE(),
                DE.DEUniqueID,
                DE.JobScrapedDate,
                1,
				2,--DE
				NULL as CityID,
				NULL as StateID,
				1 as CountryID,
				DE.City,
				DE.State,
				DE.StateShortName
            FROM DEJobScrapedCollection DE WITH (NOLOCK)
			----LEFT JOIN (SELECT CM.CityID,SM.StateID, Sm.CountryID,CityName ,SM.StateShortName
	  ----                 FROM CityMaster Cm WITH (NOLOCK)
			----	LEFT JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID=Cm.StateID AND SM.CountryID=1
			----	LEFT Join CountryMaster Com WITH (NOLOCK)  ON Com.CountryID=Sm.CountryID
			----	) x ON x.CityName=DE.City AND x.StateShortName=DE.StateShortName
            INNER JOIN JobScrapingCompany JSC WITH (NOLOCK) 
                ON Rtrim(LTRIM (JSC.Company))  = DE.Client AND IsActive=1
            LEFT JOIN JobCollection JC WITH (NOLOCK) 
                ON JC.DEUniqueID = DE.DEUniqueID
            WHERE DE.DEJobCollection BETWEEN @BatchStart AND @BatchEnd
              AND DE.Client IS NOT NULL
              AND JC.DEUniqueID IS NULL
			  AND (DE.OnetSOCCodeMasterId IS NOT NULL OR DE.OnetSOCCodeMasterId NOT LIKE '%NULL%')

            
         -- 4. Insert ONET SOCC Codes (split values)
            ;WITH CTE AS ( SELECT  value, 
                JC.JobCollectionID, 
                GETDATE() [DATE]
            FROM DEJobScrapedCollection DE WITH (NOLOCK)
            INNER JOIN JobCollection JC WITH (NOLOCK) 
                ON DE.DEUniqueID = JC.DEUniqueID
            CROSS APPLY STRING_SPLIT(DE.OnetSOCCodeMasterId, ',')
            WHERE DE.DEJobCollection BETWEEN @BatchStart AND @BatchEnd
			  AND  DE.Client IS NOT NULL
              AND JC.DEUniqueID IS NOT NULL
			  AND (DE.OnetSOCCodeMasterId IS NOT NULL OR DE.OnetSOCCodeMasterId NOT LIKE '%NULL%')
			  AND NOT EXISTS (SELECT 1 FROM ONetJobCollectionTxn WITH (NOLOCK) WHERE JobCollectionID=JC.JobCollectionID )
			  )
         INSERT INTO ONetJobCollectionTxn (
                OnetSOCCodeMasterId, JobCollectionID, CreatedDate
            )
			SELECT value,JobCollectionID,[DATE]
			FROM CTE WHERE ( value NOT LIKE '%NULL%' AND VALUE <>'' AND VALUE IS NOT NULL )
			  ;
            -- Next Batch
            SET @BatchStart = @BatchEnd + 1;
        END

        SET NOCOUNT OFF;      
    END TRY       
    BEGIN CATCH       
        EXEC dbo.Usperrorhandling;  
    END CATCH;       
END;

GO

