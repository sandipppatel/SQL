CREATE PROCEDURE [dbo].[Usp_SC_GetAll_JobCollection]      
-- =============================================      
-- Author: Suchit Khunt      
-- Create date: 08-10-2024      
-- Description: Get all job collections with pagination and search      
-- EXEC Usp_SC_GetAll_JobCollection  @SearchString = 'dev', @PageSize = 100       
-- EXEC Usp_SC_GetAll_JobCollection @SearchString = 'Banker'      
-- EXEC Usp_SC_GetAll_JobCollection  @ZipCodeIds = '6210'      
-- =============================================     
/*  
Change History  
SrNo        Updated On          Updated by              Desc  
1           03Sep2025           Sandip & Brett          Remove HTML Content from desc.   
                                                        Add this code [dbo].[udf_StripHTML](JC.JobDescription) as JobDescription     
*/  
--DECLARE    
@PageNo AS INT = 1,      
@PageSize AS INT = 200,      
@SearchString AS VARCHAR(2000) = '""',      
@OrderBy AS VARCHAR(20) = 'ExpirationDate',      
@SortBy AS VARCHAR(4) = 'DESC',      
@ZipCodeIds AS VARCHAR(2000) = null, -- '9760, 28436',      
@CityIds AS VARCHAR(1000) = null, --'2598,3193,10526,17539,18912,24778,27747',      
@StateIds AS VARCHAR(1000) = null --'10'      
AS      
BEGIN      
 SET NOCOUNT ON;      
 BEGIN TRY      
  -- Calculate the first record for pagination      
  DECLARE @firstRecord INT, @Cnt int  = 1;      
  SET @firstRecord = (@PageNo - 1) * @PageSize;      
    
     
 IF OBJECT_ID('Tempdb.dbo.#JobCollectionTbl') IS NOT NULL    
  BEGIN    
  DROP TABLE dbo.#JobCollectionTbl;    
  END    
    
 CREATE TABLE dbo.#JobCollectionTbl(RuningID int, JobCollectionID int)    
    
 INSERT INTO dbo.#JobCollectionTbl(RuningID, JobCollectionID)    
   SELECT @Cnt, JC.JobCollectionID      
     FROM JobCollection JC WITH (NOLOCK)      
    WHERE JC.JVID IS NOT NULL      
      AND JC.JVID != ''      
      AND JC.Location IS NOT NULL      
      AND JC.Location != ''      
      AND JC.Source = 'Direct Employer'      
      AND JC.IsActive = 1   
      AND JC.JobStatus= 1
    
 --- filtered by @SearchString keyword from Job collection list    
 IF @SearchString IS NOT NULL and @SearchString <> '' and @SearchString <> '""'    
  BEGIN    
   --Print 'filtered by @SearchString keyword from Job collection list'    
   SET @Cnt = @Cnt + 1    
   INSERT INTO dbo.#JobCollectionTbl(RuningID, JobCollectionID)    
   SELECT @Cnt, JC.JobCollectionID      
      FROM JobCollection JC WITH (NOLOCK) INNER JOIN dbo.#JobCollectionTbl Tbl ON tbl.JobCollectionID = JC.JobCollectionID and RuningID = (@Cnt - 1)    
     WHERE JC.JobTitle LIKE '%'+@SearchString+'%'        
  END    
    
    
 ----- filtered by @ZipCodeIds from Job collection list    
 IF @ZipCodeIds IS NOT NULL and @ZipCodeIds <> ''      
  BEGIN    
   --Print 'filtered by @ZipCodeIds from Job collection list'    
   SET @Cnt = @Cnt + 1    
   INSERT INTO dbo.#JobCollectionTbl(RuningID, JobCollectionID)    
   SELECT @Cnt, JC.JobCollectionID      
      FROM JobCollection JC WITH (NOLOCK) INNER JOIN dbo.#JobCollectionTbl Tbl ON tbl.JobCollectionID = JC.JobCollectionID and RuningID = (@Cnt - 1)    
    INNER JOIN  ZipcodeMaster ZM WITH (NOLOCK) ON ZM.zipcode = JC.zipcode      
     WHERE EXISTS (SELECT  1  FROM dbo.Split(@ZipCodeIds, ',') a where a.Data = ZM.ZIPCodeID)     
  END    
    
 ----- filtered by @CityIds from Job collection list    
 IF @CityIds IS NOT NULL and @CityIds <> ''      
  BEGIN    
   --Print 'filtered by @CityIds from Job collection list'    
   SET @Cnt = @Cnt + 1    
   INSERT INTO dbo.#JobCollectionTbl(RuningID, JobCollectionID)    
   SELECT @Cnt, JC.JobCollectionID      
      FROM JobCollection JC WITH (NOLOCK)     
    INNER JOIN dbo.#JobCollectionTbl Tbl ON tbl.JobCollectionID = JC.JobCollectionID and RuningID = (@Cnt - 1)    
    INNER JOIN ZipcodeMaster ZM WITH (NOLOCK) ON ZM.zipcode = JC.zipcode     
    INNER JOIN CityMaster CT WITH (NOLOCK) ON ZM.CityID = CT.CityID    
     WHERE EXISTS (SELECT  1  FROM dbo.Split(@CityIds, ',') a where a.Data = CT.CityID)     
  END    
     ----- filtered by @StateIds from Job collection list    
 IF @StateIds IS NOT NULL and @StateIds <> ''      
  BEGIN    
   --Print 'filtered by @StateIds from Job collection list'    
   SET @Cnt = @Cnt + 1    
   INSERT INTO dbo.#JobCollectionTbl(RuningID, JobCollectionID)    
   SELECT @Cnt, JC.JobCollectionID      
      FROM JobCollection JC WITH (NOLOCK)     
    INNER JOIN dbo.#JobCollectionTbl Tbl ON tbl.JobCollectionID = JC.JobCollectionID and RuningID = (@Cnt - 1)    
    INNER JOIN ZipcodeMaster ZM WITH (NOLOCK) ON ZM.zipcode = JC.zipcode     
    INNER JOIN CityMaster CT WITH (NOLOCK) ON ZM.CityID = CT.CityID    
    INNER JOIN StateMaster ST WITH (NOLOCK) ON CT.StateID = ST.StateID    
     WHERE EXISTS (SELECT  1  FROM dbo.Split(@StateIds, ',') a where a.Data =  ST.StateID)     
  END    
    
    
  ---------------------------------------------------------    
  DECLARE @TotalCount int  = 0     
  SELECT @TotalCount = count(1) from dbo.#JobCollectionTbl WHERE RuningID = @Cnt      
  IF OBJECT_ID('Tempdb.dbo.#finalJobCollectionTbl') IS NOT NULL    
   BEGIN    
   DROP TABLE dbo.#finalJobCollectionTbl;    
   END    
    
  CREATE TABLE dbo.#finalJobCollectionTbl(OrderID int identity(1,1), JobCollectionID int)    
    
  INSERT INTO dbo.#finalJobCollectionTbl( JobCollectionID )    
  SELECT JC.JobCollectionID      
    FROM JobCollection JC WITH (NOLOCK)      
      INNER JOIN dbo.#JobCollectionTbl Tbl ON tbl.JobCollectionID = JC.JobCollectionID     
   WHERE Tbl.RuningID = @Cnt      
    
     ORDER BY     
   CASE      
    WHEN @OrderBy = 'ExpirationDate' AND @SortBy = 'ASC' THEN JC.ExpirationDate      
    END ASC,      
   CASE      
    WHEN @OrderBy = 'ExpirationDate' AND @SortBy = 'DESC' THEN JC.ExpirationDate      
    END DESC,     
     CASE      
    WHEN @OrderBy = 'CreatedDate' AND  @SortBy = 'ASC' THEN JC.CreatedDate      
    END ASC,    
     CASE      
    WHEN @OrderBy = 'CreatedDate' AND  @SortBy = 'DESC' THEN JC.CreatedDate      
    END DESC,    
   CASE      
    WHEN @OrderBy = 'Client' AND @SortBy = 'ASC' THEN JC.Client      
    END ASC,      
     CASE      
    WHEN @OrderBy = 'Client' AND  @SortBy = 'DESC' THEN JC.Client      
    END DESC        
    OFFSET @firstRecord ROWS      
    FETCH NEXT @PageSize ROWS ONLY;      
    
    
      
    
    
  -- Select query with pagination      
    SELECT      
     JC.JobCollectionID      
    ,JC.Client      
    ,JC.JobTitle      
    ,JC.Source      
    ,JC.Location      
    ,JC.zipcode      
    ,[dbo].[udf_StripHTML](JC.JobDescription) as JobDescription      
    ,JC.IsActive      
    ,JC.PAI      
    ,JC.EAI      
    ,JC.DAI      
    ,JC.LAI      
    ,JC.CreatedDate      
    ,JC.IsExpired      
    ,JC.JVID      
    ,JC.ExpirationDate      
    ,JC.JobScrapingCompanyID      
    ,@TotalCount AS TotalCount      
    FROM JobCollection JC WITH (NOLOCK)      
      INNER JOIN dbo.#finalJobCollectionTbl Tbl ON tbl.JobCollectionID = JC.JobCollectionID     
        
      
    
    IF OBJECT_ID('Tempdb.dbo.#finalJobCollectionTbl') IS NOT NULL    
   BEGIN    
   DROP TABLE dbo.#finalJobCollectionTbl;    
   END    
    
    IF OBJECT_ID('Tempdb.dbo.#JobCollectionTbl') IS NOT NULL    
   BEGIN    
   DROP TABLE dbo.#JobCollectionTbl;    
   END    
    
 END TRY      
 BEGIN CATCH      
  -- Error handling procedure      
 EXEC uspErrorHandling;      
 END CATCH;      
 SET NOCOUNT OFF;      
END;

GO

