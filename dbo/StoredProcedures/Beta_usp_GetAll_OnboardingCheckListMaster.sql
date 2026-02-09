  
CREATE PROCEDURE [Beta_usp_GetAll_OnboardingCheckListMaster]  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 06/17/2021  
-- Description : Get All Record of dbo.OnboardingCheckListMaster  
--Parameters : Exec [Usp_GetAll_OnboardingCheckListMaster]   
-- =============================================  
 @CompanyID tinyint=1  
 ,@PageNo INT = 1  
 ,@PageSize INT = 0  
 ,@SearchString VARCHAR(100) = NULL  
 ,@OrderBy VARCHAR(50) = 'OnboardingCheckListName'  
 ,@SortBy BIT = 0 --Asc=0 ,desc=1  
   
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  IF (@PageSize = 0)  
  BEGIN  
   SELECT @PageSize = Count(0)  
   FROM OnboardingCheckListMaster where CompanyID=@CompanyID  
  END  
  
  DECLARE @firstRecord INT  
  
  SET @firstRecord = (@pageNo - 1) * @pageSize  
  
  SELECT OnboardingCheckListMasterID  
   ,OnboardingCheckListName  
   ,OCm.IsActive  
   ,OCM.CreatedDate  
   ,OCM.CreatedBy  
   ,OCM.ModifiedDate  
   ,OCM.ModifiedBy     
   ,UM.DisplayUserName as CreatedByName  
   ,mods.DisplayUserName as ModifiedByName  
   ,COUNT(0) over() AS TotalCount  
  FROM OnboardingCheckListMaster OCM WITH(NOLOCK)  
  LEFT JOIN usermaster um with(nolock) on um.userID=OCM.createdby  
  LEFT JOIN usermaster mods with(nolock) on mods.userID=OCM.ModifiedBy  
  WHERE OCM.CompanyID=@CompanyID   
  AND (  
    ((  
     @SearchString <> ''  
     AND @SearchString IS NOT NULL  
     )  
    AND OnboardingCheckListName LIKE '%' + @SearchString + '%')  
      
   OR (  
    (  
     @SearchString IS NULL  
     OR @SearchString = ''  
     )  
    AND (1 = 1)  
    ))  
  ORDER BY CASE   
    WHEN @OrderBy = 'OnboardingCheckListMasterID'  
     AND @SortBy = 0  
     THEN OnboardingCheckListMasterID  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'OnboardingCheckListMasterID'  
     AND @SortBy = 1  
     THEN OnboardingCheckListMasterID  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'OnboardingCheckListName'  
     AND @SortBy = 0  
     THEN OnboardingCheckListName  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'OnboardingCheckListName'  
     AND @SortBy = 1  
     THEN OnboardingCheckListName  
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

