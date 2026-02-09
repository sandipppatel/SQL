       
            
CREATE PROCEDURE [Beta_usp_GetAll_VendorMaster]            
 -- =============================================            
 -- Author  : Haresh Kyada            
 -- Create date : 06-09-2017               
 -- Description : Get All Record of dbo.VendorMaster            
 --Parameters : Exec [Beta_usp_GetAll_VendorMaster] @SearchString  = 'AristroSoft', @CompanyID = 1 ---@OrderBy  = 'OrganizationName', @SortBy   = 0            
  -- =============================================                    
-- Change history      
  -- =============================================         
-- SR.NO     Change Date           Changed By          Reason                  
-- 1   23-Sep-2025   Aravindhan   SearchText criteria included with email and vendor name, @IsShowInActive param included      
-- 1   23-OCT-2025   Aravindhan   Order By Org Name changes 
-- 3   23-OCT-2025   Aravindhan   Order By Created date by default changes 
--DECLARE             
    @CompanyID TINYINT = 1            
 ,@PageNo INT = 1            
 ,@PageSize INT = 0            
 ,@SearchString VARCHAR(100) = null            
 ,@OrderBy VARCHAR(50) = 'OrganizationName'            
 ,@SortBy BIT = 1 --Asc=0 ,desc=1            
 ,@IsActive BIT = NULL        
 ,@IsShowInActive BIT = 0       
AS            
BEGIN            
 BEGIN TRY            
  SET NOCOUNT ON;            
            
  IF (@PageSize = 0)            
   BEGIN            
    SELECT @PageSize = Count(0)            
    FROM VendorMaster WITH (NOLOCK)            
   END            
            
  DECLARE @firstRecord INT            
            
  SET @firstRecord = (@pageNo - 1) * @pageSize            
            
    IF OBJECT_ID('tempdb..#VendorList')IS NOT NULL            
    BEGIN            
    DROP TABLE #VendorList            
    END            
                
    CREATE TABLE #VendorList (SrNo INT IDENTITY(1,1), VendorID INT NOT NULL )            
      IF @IsActive = 1           
 BEGIN          
  INSERT INTO #VendorList(VendorID)            
  Select VendorID--, VendorName, LEFT(VendorName,1),  ActiveText=CASE WHEN IsActive=1 THEN 'Deactive' ELSE 'Active' END              
  from  VendorMaster VM WITH (NOLOCK) WHERE IsActive = 1 and LEFT(ISNULL(VendorName, OrganizationName),1) Between 'a' and 'z'            
     ORDER BY IsActive ASC,LEFT(ISNULL(VendorName, OrganizationName),1) ASC            
              
  INSERT INTO #VendorList(VendorID)            
     Select  VendorID--, VendorName, LEFT(VendorName,1),  ActiveText=CASE WHEN IsActive=1 THEN 'Deactive' ELSE 'Active' END              
  from  VendorMaster VM WITH (NOLOCK) WHERE IsActive = 1 and  LEFT(ISNULL(VendorName, OrganizationName),1) in ('1','2','3','4','5','6','7','8','9','0', '"')            
    ORDER BY IsActive ASC,LEFT(ISNULL(VendorName, OrganizationName),1) ASC            
    END          
    ELSE IF @IsActive = 0 OR @IsActive is null          
 BEGIN          
  INSERT INTO #VendorList(VendorID)            
  Select VendorID--, VendorName, LEFT(VendorName,1),  ActiveText=CASE WHEN IsActive=1 THEN 'Deactive' ELSE 'Active' END              
  from  VendorMaster VM WITH (NOLOCK)          
   WHERE ((IsActive = 0 and IsActive = @IsActive) OR (@IsActive is null and 1 = 1 ))          
   and LEFT(ISNULL(VendorName, OrganizationName),1) Between 'a' and 'z'            
   ORDER BY IsActive DESC,LEFT(ISNULL(VendorName, OrganizationName),1) ASC            
               
  INSERT INTO #VendorList(VendorID)            
     Select  VendorID--, VendorName, LEFT(VendorName,1),  ActiveText=CASE WHEN IsActive=1 THEN 'Deactive' ELSE 'Active' END              
  from  VendorMaster VM WITH (NOLOCK)             
  WHERE ((IsActive = 0 and IsActive = @IsActive) OR (@IsActive is null and 1 = 1 ))          
   and  LEFT(ISNULL(VendorName, OrganizationName),1) in ('1','2','3','4','5','6','7','8','9','0', '"')            
   ORDER BY IsActive DESC,LEFT(ISNULL(VendorName, OrganizationName),1) ASC             
      END          
            
  SELECT VM.VendorID            
   ,ISNULL(VendorName, OrganizationName) VendorName            
   ,OrganizationName         
   ,Email            
   ,IsSubContractor            
   ,IsActive            
   ,ActiveText=CASE WHEN IsActive=1 THEN 'Deactive' ELSE 'Active' END            
   ,VendorTypeID            
   ,CompanyID            
   ,IsBlackListed            
   ,Mobile=stuff(stuff(Mobile, 4, 0, '-'), 8, 0, '-')            
   ,Office=stuff(stuff(Office, 4, 0, '-'), 8, 0, '-')            
   ,Fax=stuff(stuff(Fax, 4, 0, '-'), 8, 0, '-')            
   ,IsSubscribed            
   ,CreatedBy            
   ,CreatedDate=CONVERT(VARCHAR(20),CreatedDate,101)            
   ,ModifiedBy            
   ,ModifiedDate=CONVERT(VARCHAR(20),ModifiedDate,101)            
   ,COUNT(0) OVER () AS TotalCount            
  FROM VendorMaster VM WITH (NOLOCK)            
   INNER JOIN #VendorList T ON t.VendorID = VM.VendorID            
  WHERE CompanyID=@CompanyID AND            
   ( (@IsActive is not null and IsActive=@IsActive) or (@IsActive is null and 1=1)  ) and             
    ((( @SearchString <> ''            
     AND @SearchString IS NOT NULL            
     ) AND (OrganizationName LIKE '%' + @SearchString + '%')        
          
  OR (Email LIKE '%' + @SearchString + '%')              
        OR (VendorName  LIKE '%' + @SearchString + '%' )         
        
    )            
   OR (            
   (            
     @SearchString IS NULL            
     OR @SearchString = ''            
     )            
    AND (1 = 1)            
    ))            
  AND (((@IsShowInActive > 0) AND (1 = 1))            
                    OR ((@IsShowInActive = 0) AND (IsActive = 1)))            
  ORDER BY             
    --CASE             
    --WHEN @OrderBy  = 'IsActive' and @SortBy = 0            
    --    THEN IsActive            
    --END ASC             
    --,CASE             
    --WHEN @OrderBy  = 'IsActive' and @SortBy = 1            
    --    THEN IsActive            
    --END DESC            
   CASE             
    WHEN  @OrderBy = 'Email'              
     AND @SortBy = 0            
     THEN Email            
    END ASC            
    ,CASE             
    WHEN  @OrderBy = 'Email'              
     AND @SortBy = 1            
     THEN Email            
    END DESC            
   ,CASE             
    WHEN @OrderBy = 'VendorName'            
     AND @SortBy = 0            
     THEN VendorName            
    END ASC            
   ,CASE             
    WHEN @OrderBy = 'VendorName'            
     AND @SortBy = 1            
     THEN VendorName            
    END DESC            
   ,CASE             
    WHEN @OrderBy = 'OrganizationName'            
     AND @SortBy = 0            
     THEN OrganizationName            
    END ASC            
   ,CASE             
    WHEN @OrderBy = 'OrganizationName'            
     AND @SortBy = 1            
     THEN OrganizationName            
    END DESC       
  ,CASE           
    WHEN @OrderBy = 'CreatedDate'          
     AND @SortBy = 0          
     THEN CreatedDate          
    END ASC          
   ,CASE           
    WHEN @OrderBy = 'CreatedDate'          
     AND @SortBy = 1          
     THEN CreatedDate          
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

