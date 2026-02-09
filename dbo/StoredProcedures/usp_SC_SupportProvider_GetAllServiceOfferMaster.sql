
  
CREATE PROCEDURE[usp_SC_SupportProvider_GetAllServiceOfferMaster]  
-- =============================================  
-- Author  : Ravisha
-- Create date : 03-Oct-2024  
-- Description : Get All Record of ServiceOfferMaster  
--Parameters : Exec [usp_SC_SupportProvider_GetAllServiceOfferMaster]   
-- =============================================   
 @PageNo INT = 1  
 ,@PageSize INT = 0  
 ,@SearchString VARCHAR(100) = NULL  
 ,@OrderBy VARCHAR(50) = 'ServiceOfferName'  
 ,@SortBy BIT = 0 --Asc=0 ,desc=1  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  IF (@PageSize = 0)  
  BEGIN  
   SELECT @PageSize = Count(0)  
   FROM ServiceOfferMaster  
  END  
  
  DECLARE @firstRecord INT  
  
  SET @firstRecord = (@pageNo - 1) * @pageSize  
  
  SELECT ServiceOfferID  
   ,ServiceOfferName  
   ,COUNT(0) over() AS TotalCount  
  FROM ServiceOfferMaster  
  WHERE IsActive = 1 AND ((  
    (  
     @SearchString <> ''  
     AND @SearchString IS NOT NULL  
     )  
    AND ServiceOfferName LIKE '%' + @SearchString + '%'  
    )  
   OR (  
    (  
     @SearchString IS NULL  
     OR @SearchString = ''  
     )  
    AND (1 = 1)  
    ))  
  ORDER BY CASE   
    WHEN @OrderBy = 'ServiceOfferID'  
     AND @SortBy = 0  
     THEN ServiceOfferID  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'ServiceOfferID'  
     AND @SortBy = 1  
     THEN ServiceOfferID  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'ServiceOfferName'  
     AND @SortBy = 0  
     THEN ServiceOfferName  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'ServiceOfferName'  
     AND @SortBy = 1  
     THEN ServiceOfferName  
    END DESC  
    Offset @firstRecord rows  
  
  FETCH NEXT @pageSize rows ONLY  
  OPTION (RECOMPILE);  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

