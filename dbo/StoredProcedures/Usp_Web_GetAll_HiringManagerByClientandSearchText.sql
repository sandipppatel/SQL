
CREATE PROCEDURE[Usp_Web_GetAll_HiringManagerByClientandSearchText]  
  
-- =============================================  
-- Author:  Ravisha Joshi  
-- Create date: 18-June-2024  
-- Description: Get list of all hiring manager by clientid and search text  
-- =============================================  
 @ClientID int = null,  
 @SearchText VARCHAR(100) = NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  IF @ClientID IS NULL OR @ClientID = 1   
  BEGIN  
  SELECT chm.ClientHiringManagerID  
     ,CHM.ClientHiringManagerName  
     ,CHM.Email  
    from ClientHiringManagerMaster chm with (nolock)  
    left outer join DepartmentMaster dm with (nolock) on dm.DepartmentID=chm.DepartmentID  
   where chm.ClientID=1 AND   
    ((@SearchText IS NOT NULL AND @SearchText <> '' AND CHM.ClientHiringManagerName LIKE @SearchText+'%')   
                    OR ((@SearchText IS NULL OR @SearchText = '') AND 1=1))  
   ORDER BY chm.ClientHiringManagerName ASC  
  END  
  ELSE  
  BEGIN  
  SELECT chm.ClientHiringManagerID  
     ,CHM.ClientHiringManagerName  
     ,CHM.Email  
    from ClientHiringManagerMaster chm with (nolock)  
   where ((@ClientID > 0 AND chm.ClientID=@ClientID) OR (@ClientID = 0 AND 1=1))  
     AND   
    ((@SearchText IS NOT NULL AND @SearchText <> '' AND CHM.ClientHiringManagerName LIKE @SearchText+'%')   
                    OR ((@SearchText IS NULL OR @SearchText = '') AND 1=1))  
   ORDER BY chm.ClientHiringManagerName ASC  
  END  
 SET NOCOUNT OFF  
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;   
END

GO

