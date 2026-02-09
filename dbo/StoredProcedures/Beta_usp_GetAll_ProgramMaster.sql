CREATE PROCEDURE [Beta_usp_GetAll_ProgramMaster]  
-- =============================================  
-- Author  : Brajesh Kumar  
-- Create date : 13-05-2024  
-- Description : Get All Record of dbo.ProgramMaster  
--Parameters : Exec [Beta_usp_GetAll_ProgramMaster]   
-- =============================================  
 @PageNo INT = 1  
 ,@PageSize INT = 0  
 ,@SearchString VARCHAR(100) = NULL  
 ,@OrderBy VARCHAR(50) = 'ProgramID'  
 ,@SortBy BIT = 0 --Asc=0 ,desc=1  
   
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  IF (@PageSize = 0)  
  BEGIN  
   SELECT @PageSize = Count(0)  
   FROM ProgramMaster where IsActive=1  
  END  
  
  DECLARE @firstRecord INT  
  
  SET @firstRecord = (@pageNo - 1) * @pageSize  
  
  SELECT ProgramID  
   ,ProgramName  
   ,IsActive  
   ,COUNT(0) over() AS TotalCount  
  FROM ProgramMaster  
  WHERE IsActive=1   
  AND (  
    ((  
     @SearchString <> ''  
     AND @SearchString IS NOT NULL  
     )  
    AND ProgramName LIKE '%' + @SearchString + '%')  
      
   OR (  
    (  
     @SearchString IS NULL  
     OR @SearchString = ''  
     )  
    AND (1 = 1)  
    ))  
  ORDER BY CASE   
    WHEN @OrderBy = 'ProgramID'  
     AND @SortBy = 0  
     THEN ProgramID  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'ProgramID'  
     AND @SortBy = 1  
     THEN ProgramID  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'ProgramName'  
     AND @SortBy = 0  
     THEN ProgramName  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'ProgramName'  
     AND @SortBy = 1  
     THEN ProgramName  
    END DESC Offset @firstRecord rows  
  
  FETCH NEXT @pageSize rows ONLY  
  OPTION (RECOMPILE);  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

