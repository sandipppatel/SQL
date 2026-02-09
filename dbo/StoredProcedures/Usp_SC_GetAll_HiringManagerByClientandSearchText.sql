
  
CREATE PROCEDURE [Usp_SC_GetAll_HiringManagerByClientandSearchText]    
    
-- =============================================    
-- Author:  Ravisha Joshi    
-- Create date: 18-June-2024    
-- Description: Get list of all hiring manager by clientid and search text    
-- =============================================    
 --declare
 @ClientID NVARCHAR(200) = null,    
 @SearchText VARCHAR(100) = NULL    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
  IF @ClientID IS NOT NULL OR @ClientID <> ''       
  BEGIN    
  SELECT chm.ClientHiringManagerID    
     ,CHM.ClientHiringManagerName    
     ,CHM.Email    
    from ClientHiringManagerMaster chm with (nolock)    
   where (ClientID IN (SELECT Data FROM dbo.Split(@ClientID,',')))    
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

