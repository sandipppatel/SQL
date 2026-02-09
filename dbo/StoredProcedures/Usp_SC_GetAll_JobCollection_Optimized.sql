
CREATE PROCEDURE [dbo].[Usp_SC_GetAll_JobCollection_Optimized]         
-- =============================================      
-- Author:        Suchit Khunt      
-- Create date:   08-10-2025      
-- Description:   Get all job collections with pagination and search      
-- EXEC [Usp_SC_GetAll_JobCollection_Optimized] @SearchString = 'dev',@ZipCodeIds=NULL,@CityIds=NULL, @StateIds=NULL      
-- ============================================= 
/*  
Change History  
Srno   Updated date   User            DESC  
1      27-Oct-2025    Sunil Jadhav    Updated logic to get jobs based on names insted of iDs of location 
*/
--DECLARE
    @PageNo AS INT = 1,      
    @PageSize AS INT = 10,      
    @SearchString AS NVARCHAR(MAX) = NULL,      
    @OrderBy AS VARCHAR(20) = 'CreatedDate',      
    @SortBy AS VARCHAR(4) = 'DESC',      
    @ZipCodeIds AS NVARCHAR(MAX) = NULL,      
	@CityIds AS NVARCHAR(MAX) =NULL,      
	@StateIds AS NVARCHAR(MAX) = NULL,      
    @TalentChannelID AS INT=NULL               
        
AS        
BEGIN        
    SET NOCOUNT ON;        
        
    BEGIN TRY 
        DECLARE @FirstRecord INT = (@PageNo - 1) * @PageSize;        
         
        ;WITH FilteredJobs AS (
    SELECT 
        JC.JobCollectionID,
        ROW_NUMBER() OVER (
            ORDER BY JC.JobCollectionID DESC
        ) AS RowNum
    FROM [vw_JobCollectionWithCityStateLocationIndexed] JC 
    WHERE  ( @SearchString IS NULL 
            OR LTRIM(RTRIM(@SearchString)) = '' 
            OR JC.JobTitle LIKE '%' + LTRIM(RTRIM(@SearchString)) + '%')
			
	  AND (@CityIds IS NULL OR JC.CityName IN (  
            SELECT Data FROM dbo.Split(@CityIds, ',')))

        AND ( @ZipCodeIds IS NULL OR @ZipCodeIds = ''
            OR JC.ZipCode IN (SELECT Data FROM dbo.Split(@ZipCodeIds, ',')) )

        AND ( @StateIds IS NULL OR @StateIds = ''
            OR JC.StateName IN (SELECT Data FROM dbo.Split(@StateIds, ',')) )
          )

        SELECT (SELECT COUNT(1) AS TotalCount FROM FilteredJobs)as TotalCount,    
                JC.JobCollectionID,    
                JC.JobTitle,        
                JC.Location,        
                JC.Zipcode,        
                [dbo].[udf_StripHTML](JC.JobDescription) AS JobDescription,        
                JC.JVID    
        FROM FilteredJobs FS       
           inner join  JobCollection JC   WITH (NOLOCK)   
            ON FS.JobCollectionID= JC.JobCollectionID        
        WHERE RowNum BETWEEN @FirstRecord + 1 AND @FirstRecord + @PageSize;        
    
   END TRY        
    BEGIN CATCH        
        EXEC uspErrorHandling;        
    END CATCH        
    SET NOCOUNT OFF;        
END

GO

