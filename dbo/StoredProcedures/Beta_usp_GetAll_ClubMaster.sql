CREATE PROCEDURE [Beta_usp_GetAll_ClubMaster]
  
 -- =============================================  
 -- Author  : Haresh Kyada  
 -- Create date : 06-03-2021  
 -- Description : Get All Record of dbo.ClubMaster  
 -- =============================================  
 @CompanyID tinyint=1  
 ,@PageNo INT = 1  
 ,@PageSize INT = 0  
 ,@SearchString VARCHAR(100) = NULL  
 ,@OrderBy VARCHAR(50) = 'ClubName'  
 ,@SortBy BIT = 0 --Asc=0 ,desc=1  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  IF (@PageSize = 0)  
   BEGIN  
    SELECT @PageSize = Count(0)  
    FROM ClubMaster WITH (NOLOCK) WHERE CompanyID=@CompanyID  
   END  
  
  DECLARE @firstRecord INT  
  
  SET @firstRecord = (@pageNo - 1) * @pageSize  
  
  SELECT ClubID  
   ,ClubName  
   ,CompanyID  
   ,COUNT(0) OVER () AS TotalCount
   ,ColorCode=CASE WHEN ClubID=1 THEN '#8e44ad' WHEN   ClubID=2 THEN '#f39c12'  WHEN ClubID=3 THEN '#27ae60'  WHEN ClubID=4 THEN '#7f8c8d' end
  FROM ClubMaster WITH (NOLOCK)  
  WHERE CompanyID=@CompanyID   
  AND ((  
    (  
     @SearchString <> ''  
     AND @SearchString IS NOT NULL  
     )  
    AND ClubName LIKE '%' + @SearchString + '%'  
    )  
   OR (  
    (  
     @SearchString IS NULL  
     OR @SearchString = ''  
     )  
    AND (1 = 1)  
    ))  
  ORDER BY CASE   
    WHEN @OrderBy = 'ClubID'  
     AND @SortBy = 0  
     THEN ClubID  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'ClubID'  
     AND @SortBy = 1  
     THEN ClubID  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'ClubName'  
     AND @SortBy = 0  
     THEN ClubName  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'ClubName'  
     AND @SortBy = 1  
     THEN ClubName  
    END DESC Offset @firstRecord rows  
  
  FETCH NEXT @pageSize rows ONLY  
  OPTION (RECOMPILE);  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

