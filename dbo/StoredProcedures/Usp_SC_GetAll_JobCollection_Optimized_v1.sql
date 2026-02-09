
CREATE PROCEDURE [dbo].[Usp_SC_GetAll_JobCollection_Optimized_v1]       
/*    
 =============================================        
-- Author:        sunil Jadhav      
-- Create date:   30-10-2025       
 Description: Fetch the JobCollection data       
 =============================================      
 Change History    
 SrNo       Updated on      UpdatedBy           DESC    
   
DECLARE           
*/    
    @PageNo INT = 1,              
    @PageSize INT =10,              
    @SearchString VARCHAR(2000) = NULL,              
    @OrderBy VARCHAR(20) = 'ExpirationDate',              
    @SortBy VARCHAR(4) = 'DESC',              
    @ZipCodeIds VARCHAR(2000) = NULL,              
    @CityIds VARCHAR(1000) = NULL,              
    @StateIds VARCHAR(1000) = NULL       
/*              
EXEC Usp_SC_GetAll_JobCollection_Optimized   @SearchString = null, @StateIds='19'             
*/              
AS              
BEGIN              
    SET NOCOUNT ON;              
        
    BEGIN TRY              
        DECLARE @FirstRecord INT = (@PageNo - 1) * @PageSize;              
    
    DROP TABLE IF EXISTS #FilteredJobs;        
    CREATE TABLE #FilteredJobs( ID INT IDENTITY(1,1), JobCollectionID INT)    
    DROP TABLE IF EXISTS #FinalJobs;        
    CREATE TABLE #FinalJobs(ID INT IDENTITY(1,1), JobCollectionID INT)    
    
    IF @CityIds = 87699    
        SET @CityIds = 3352    
        
    
    
    INSERT INTO #FilteredJobs(JobCollectionID)    
    SELECT DISTINCT JC.JobCollectionID     
    FROM vw_JobCollectionWithLocationIndexed JC WITH (NOLOCK)        
    INNER JOIN StateMaster SM ON JC.StateID = SM.StateID and PATINDEX('%'+ SM.StateShortName +'%', jc.Location) >= 1    
    WHERE              
        -- Search filter        
        (@SearchString IS NULL OR @SearchString = ''         
            OR JC.JobTitle LIKE '%' + @SearchString + '%')              
        
        -- ZipCode filter        
        AND (@ZipCodeIds IS NULL OR JC.ZIPCodeID IN (        
            SELECT Data FROM dbo.Split(@ZipCodeIds, ',')        
        ))        
        
        -- City filter        
        AND ((@CityIds IS NULL and 1=1)    
            OR (@CityIds IS NOT NULL and (JC.CityID IN (        
            SELECT Data FROM dbo.Split(@CityIds, ','))     
            AND EXISTS(Select  1  from CityMaster CM WITH(NOLOCK)     
                WHERE JC.CityID = CM.CityID and     
                PATINDEX('%'+ CASE WHEN @CityIds = 3352 then 'Fort Lauderdale' else CM.CityName END +'%', jc.Location) >= 1)))    
        )        
        
        -- State filter        
        AND (@StateIds IS NULL OR SM.StateID IN (        
            SELECT Data FROM dbo.Split(@StateIds, ',')        
        ))        
       
    
          
        INSERT INTO #FinalJobs(JobCollectionID )    
        Select  JCC.JobCollectionID from JobCollection JCC WITH(NOLOCK)      
        WHERE EXISTS(Select 1 from #FilteredJobs  FJC WITH (NOLOCK)     
            WHERE JCC.JobCollectionID= FJC.JobCollectionID)    
        Order by JCC.JobCollectionSourceID asc, JCC.CreatedDate desc,JCC.JobCollectionID DESC    
            OFFSET @FirstRecord ROWS FETCH NEXT @PageSize ROWS ONLY                           
    
    
        DECLARE @TotalCount int  = 0     
        SELECT @TotalCount =  COUNT(1) FROM #FilteredJobs;    
  
        SELECT  @TotalCount as TotalCount,          
                JC.JobCollectionID,          
                JC.JobTitle,              
                JC.Location,              
                JC.Zipcode,              
                [dbo].[udf_StripHTML](JC.JobDescription) AS JobDescription,      
                JC.JVID          
        FROM #FinalJobs FS WITH(NOLOCK)            
        INNER JOIN  JobCollection JC WITH (NOLOCK) ON FS.JobCollectionID= JC.JobCollectionID     
            Order by FS.ID ASC    
    
    
    
    DROP TABLE IF EXISTS #FilteredJobs;        
    DROP TABLE IF EXISTS #FinalJobs;      
          
    END TRY              
    BEGIN CATCH              
        EXEC uspErrorHandling;              
    END CATCH              
    SET NOCOUNT OFF;              
END

GO

