CREATE PROCEDURE [dbo].[Usp_SC_GetAll_JobCollection_Optimized_With_Value]         
(
--============================================= 
--Author: Haresh Kyada Date: 2025-10-29 Description: Fetch the JobCollection data
--=============================================
    @PageNo INT = 1,                
    @PageSize INT = 10,                
    @SearchString VARCHAR(2000) = NULL,                
    @OrderBy VARCHAR(50) = 'ExpirationDate',                
    @SortBy VARCHAR(4) = 'DESC',                
    @ZipCodeIds NVARCHAR(MAX) = NULL,                
    @CityIds NVARCHAR(MAX) = NULL,                
    @StateIds NVARCHAR(MAX) = NULL         
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        DECLARE @FirstRecord INT = (@PageNo - 1) * @PageSize;

        -- 🔹 Log parameters
        DECLARE @ParamSummary NVARCHAR(MAX);
        SET @ParamSummary = 
            'PageNo=' + CAST(ISNULL(@PageNo, 0) AS NVARCHAR(20)) + ', ' +
            'PageSize=' + CAST(ISNULL(@PageSize, 0) AS NVARCHAR(20)) + ', ' +
            'SearchString=' + ISNULL(@SearchString, 'NULL') + ', ' +
            'OrderBy=' + ISNULL(@OrderBy, 'NULL') + ', ' +
            'SortBy=' + ISNULL(@SortBy, 'NULL') + ', ' +
            'ZipCodeIds=' + ISNULL(@ZipCodeIds, 'NULL') + ', ' +
            'CityIds=' + ISNULL(@CityIds, 'NULL') + ', ' +
            'StateIds=' + ISNULL(@StateIds, 'NULL');

        --INSERT INTO Errors(ErrorDateTime, ErrorMessage, ErrorDescription)
        --SELECT GETDATE(), 'Params', @ParamSummary;

        -----------------------------------------------------
        -- Create temp tables for State, City, and Zip
        -----------------------------------------------------
        DROP TABLE IF EXISTS #TempState;
        DROP TABLE IF EXISTS #TempCity;
        DROP TABLE IF EXISTS #TempZipcode;

        SELECT StateName, StateShortName
        INTO #TempState
        FROM OPENJSON(@StateIds)
        WITH (
            StateName NVARCHAR(100),
            StateShortName NVARCHAR(100)
        );

        SELECT  
            c.CityName,
            sm.StateName,
            sm.StateShortName
        INTO #TempCity
        FROM OPENJSON(@CityIds)
        WITH (
            CityName NVARCHAR(200),
            SM NVARCHAR(MAX) AS JSON
        ) AS c
        CROSS APPLY OPENJSON(c.SM)
        WITH (
            StateName NVARCHAR(200),
            StateShortName NVARCHAR(50)
        ) AS sm;

        SELECT  
            z.ZIPCode,
            c.CityName,
            s.StateName,
            s.StateShortName
        INTO #TempZipcode
        FROM OPENJSON(@ZipCodeIds)
        WITH (
            ZIPCode NVARCHAR(20),
            CM NVARCHAR(MAX) AS JSON
        ) AS z
        CROSS APPLY OPENJSON(z.CM)
        WITH (
            CityName NVARCHAR(200),
            SM NVARCHAR(MAX) AS JSON
        ) AS c
        CROSS APPLY OPENJSON(c.SM)
        WITH (
            StateName NVARCHAR(200),
            StateShortName NVARCHAR(50)
        ) AS s;

        -----------------------------------------------------
        -- Combine all location filters
        -----------------------------------------------------
        DROP TABLE IF EXISTS #AllLocations;
        SELECT ZIPCode, CityName, StateName, StateShortName
        INTO #AllLocations
        FROM (
            SELECT ZIPCode, CityName, StateName, StateShortName FROM #TempZipcode
            UNION ALL
            SELECT NULL AS ZIPCode, CityName, StateName, StateShortName FROM #TempCity
            UNION ALL
            SELECT NULL AS ZIPCode, NULL AS CityName, StateName, StateShortName FROM #TempState
        ) AS AllLocs;

        -----------------------------------------------------
        -- Filter job collections
        -----------------------------------------------------
        DROP TABLE IF EXISTS #FilteredJobs;
        CREATE TABLE #FilteredJobs (JobCollectionID INT PRIMARY KEY);

        INSERT INTO #FilteredJobs (JobCollectionID)
        SELECT DISTINCT JC.JobCollectionID
        FROM vw_JobCollectionWithLocationValueIndexed JC WITH (NOLOCK)
        INNER JOIN #AllLocations L
            ON (
                (L.ZIPCode IS NOT NULL AND L.ZIPCode = JC.Zipcode AND L.CityName = JC.CityName AND L.StateName = JC.StateName )
                OR (L.ZIPCode IS NULL AND L.CityName IS NOT NULL AND L.CityName = JC.CityName AND L.StateName = JC.StateName)
                OR (L.ZIPCode IS NULL AND L.CityName IS  NULL AND L.StateName IS NOT NULL AND L.StateName = JC.StateName AND L.StateShortName = JC.StateShortName)
                
            )
        WHERE (@SearchString IS NULL OR @SearchString = '' OR JC.JobTitle LIKE '%' + @SearchString + '%');

        -----------------------------------------------------
        -- Final output with paging & sorting
        -----------------------------------------------------
        DECLARE @Sql NVARCHAR(MAX);
        
            SELECT 
                COUNT(1) OVER() AS TotalCount,
                JC.JobCollectionID,
                JC.JobTitle,
                JC.Location,
                JC.Zipcode,
                [dbo].[udf_StripHTML](JC.JobDescription) AS JobDescription,
                JC.JVID
            FROM #FilteredJobs FJ
            INNER JOIN JobCollection JC WITH (NOLOCK)
                ON JC.JobCollectionID = FJ.JobCollectionID
			Order by JC.JobCollectionSourceID asc, JC.CreatedDate desc,JC.JobCollectionID DESC      
			OFFSET @FirstRecord ROWS FETCH NEXT @PageSize ROWS ONLY 

      
	    --select * from  #TempZipcode;
     --   select * from  #TempCity;
     --   select * from  #TempState;
        -----------------------------------------------------
        -- Cleanup
        -----------------------------------------------------
        DROP TABLE IF EXISTS #TempZipcode;
        DROP TABLE IF EXISTS #TempCity;
        DROP TABLE IF EXISTS #TempState;
        DROP TABLE IF EXISTS #AllLocations;
        DROP TABLE IF EXISTS #FilteredJobs;
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH

    SET NOCOUNT OFF;
END

GO

