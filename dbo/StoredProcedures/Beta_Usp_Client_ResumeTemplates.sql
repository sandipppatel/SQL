CREATE PROCEDURE [Beta_Usp_Client_ResumeTemplates]  
/*  
Author  : Sweta Rana  
Created On : 2-10-2020  
Description : Client Resume Templates  
Parameters :      
EXEC  [dbo].[Beta_Usp_Client_ResumeTemplates]  
    @PageNo  = 3  
    ,@PageSize  = 0  
    ,@ClientID=23   
*/  
   
  @PageNo INT = 1  
 ,@PageSize INT = 10  
 ,@ClientID int = 0  
 ,@SearchString VARCHAR(100) = NULL  
 ,@OrderBy VARCHAR(50) = 'ClientResumeTemplateID'  
 ,@SortBy BIT = 0 --Asc=0 ,desc=1  
 ,@CompanyID tinyint=1  
   
AS  
BEGIN  
 BEGIN TRY  
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
  SET NOCOUNT ON  
  
  
  DECLARE @firstRecord INT = 0 ;  
  IF(@PAGESIZE=0) AND EXISTS(Select 1 from ClientResumeTemplateDocument WITH(NOLOCK) where CompanyID = @CompanyID AND ClientID=@ClientID)  
  BEGIN  
    Select @PageSize=count(0) from ClientResumeTemplateDocument WITH(NOLOCK) where CompanyID = @CompanyID AND ClientID=@ClientID  
  END  
  ELSE   
  BEGIN  
    SET @PageSize =1;  
  END  
  
  SET @firstRecord = (@pageNo - 1) * @pageSize  
  
    
  SELECT ClientResumeTemplateID  
     ,FileDocument   
     ,FileType  
     ,FileExtension  
     ,[FileName]  
     ,ClientID  
     ,UM.DisplayUserName UserName   
     ,CRT.CreatedDate   
     ,CRT.IsActive  
     ,Count(1) Over() as TotalCount     
  FROM ClientResumeTemplateDocument CRT WITH (NOLOCK)  
    INNER JOIN UserMaster UM WITH(NOLOCK) ON CRT.CreatedBy = UM.UserID  
  WHERE ClientID=@ClientID AND CRT.CompanyID= @CompanyID  
  AND (  
    (  
     @SearchString <> ''  
     AND @SearchString IS NOT NULL  
     )  
    AND FileName LIKE '%' + @SearchString + '%'   
      
   OR (  
    (  
     @SearchString IS NULL  
     OR @SearchString = ''  
     )  
    AND (1 = 1)  
    ))  
  ORDER BY ClientResumeTemplateID ASC   
  Offset @firstRecord rows  
  FETCH NEXT @pageSize rows ONLY;  
  
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

