CREATE PROCEDURE [Beta_usp_GetAll_ContractMaster]  
 -- =============================================  
 -- Author  : Haresh Kyada  
 -- Create date : 06-09-2017   
 -- Description : Get All Record of dbo.ContractMaster  
 --Parameters : Exec [Beta_usp_GetAll_ContractMaster] 14,1,20,'ContractName',0  
 -- =============================================  
/*  
----------------------------------------------------------------------------------------------------  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo.                        UpdatedDate                    UpdatedBy                     Description  
1.        08 Nov 2023     Shailesh Desai      Taking Contract for US Country  
  
*/  
 @CompanyID tinyint=1  
 ,@PageNo INT = 1  
 ,@PageSize INT = 0  
 ,@SearchString VARCHAR(100) = NULL  
 ,@OrderBy VARCHAR(50) = 'ContractName'  
 ,@SortBy BIT = 0 --Asc=0 ,desc=1  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  IF (@PageSize = 0)  
   BEGIN  
    SELECT @PageSize = Count(0)  
    FROM ContractMaster WITH (NOLOCK)  
   END  
  
  DECLARE @firstRecord INT  
  SET @firstRecord = (@pageNo - 1) * @pageSize  
  
  SELECT cm.ContractID  
     ,cm.ContractName  
     --,ContractNote  
     ,cm.CompanyID  
     ,cm.IsActive  
     ,cm.ContractTypeID  
     ,cpm.CompanyName  
     ,ctm.ContractTypeText  
     ,COUNT(0) OVER () AS TotalCount  
  FROM ContractMaster cm WITH (NOLOCK)  
   INNER JOIN ContractTypeMaster ctm on ctm.ContractTypeID=cm.ContractTypeID  
   INNER JOIN CompanyMaster cpm on cpm.CompanyID=cm.CompanyID  
  WHERE CM.CompanyID=@CompanyID AND CountryID = 1  
  AND (  
    (  
     @SearchString <> ''  
     AND @SearchString IS NOT NULL  
     )  
    AND ContractName LIKE '%' + @SearchString + '%'  
      
   OR (  
    (  
     @SearchString IS NULL  
     OR @SearchString = ''  
     )  
    AND (1 = 1)  
    ))  
  ORDER BY CASE   
    WHEN @OrderBy = 'ContractID'  
     AND @SortBy = 0  
     THEN cm.ContractID  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'ContractID'  
     AND @SortBy = 1  
     THEN cm.ContractID  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'ContractName'  
     AND @SortBy = 0  
     THEN cm.ContractName  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'ContractName'  
     AND @SortBy = 1  
     THEN cm.ContractName  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'ContractNote'  
     AND @SortBy = 0  
     THEN cm.ContractNote  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'ContractNote'  
     AND @SortBy = 1  
     THEN cm.ContractNote  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'CompanyName'  
     AND @SortBy = 0  
     THEN cpm.CompanyName  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'CompanyName'  
     AND @SortBy = 1  
     THEN cpm.CompanyName  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'IsActive'  
     AND @SortBy = 0  
     THEN cm.IsActive  
    END Desc  
   ,CASE   
    WHEN @OrderBy = 'IsActive'  
     AND @SortBy = 1  
     THEN cm.IsActive  
    END Asc  
   ,CASE   
    WHEN @OrderBy = 'ContractTypeText'  
     AND @SortBy = 0  
     THEN ctm.ContractTypeText  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'ContractTypeText'  
     AND @SortBy = 1  
     THEN ctm.ContractTypeText  
    END DESC Offset @firstRecord rows  
  
  FETCH NEXT @pageSize rows ONLY  
  OPTION (RECOMPILE);  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

