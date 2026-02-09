    
 CREATE PROCEDURE [Beta_usp_All_ClientInterviewTemplate]    
 /*    
Author  : HARESH KYADA    
Created On : 09/22/2017    
Description : Client intervire template ...............    
------------------------------------------------------------------------------------------------------      
--SrNo.       UpdatedDate       UpdatedBy             Description      
--1           26-Aug-2025  Ravisha Joshi         Add search parameter - 11962  
------------------------------------------------------------------------------------------------------      
*/    
 @CompanyID TINYINT=NULL    
 ,@ClientID INT =null    
 ,@PageNo INT = 1    
 ,@PageSize INT = 10    
 ,@IsActive BIT=0    
 ,@TemplateType INT=0     
 ,@SearchString VARCHAR(100) = NULL   
 ,@OrderBy VARCHAR(50) = 'InterviewTitleText'      
 ,@SortBy BIT = 0 --Asc=0 ,desc=1     
AS    
BEGIN    
 BEGIN TRY    
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
  SET NOCOUNT ON    
  IF @OrderBy = ''      
        SET @OrderBy = 'InterviewTitleText'      
    
  DECLARE @firstRecord INT    
  SET @firstRecord = (@pageNo - 1) * @pageSize    
  IF @ClientID=0    
   BEGIN    
    SET @ClientID=NULL    
   END    
  IF(@PageSize=0)    
   BEGIN    
    SELECT @PageSize=COUNT(0) FROM ClientInterviewTemplate chm WITH (NOLOCK)    
     WHERE CHM.CompanyID=@CompanyID AND TemplateType=@TemplateType AND ClientID = ISNULL(@ClientID,clientID) AND ((@IsActive=1 AND IsActive=@IsActive) OR (@IsActive=0 AND 1=1))    
   END    
  IF(@PageSize=0)    
   BEGIN    
    SET @PageSize=10    
   END    
    IF @SearchString = '""'      
        SET @SearchString = NULL   
      
    SELECT ClientInterviewTemplateID    
    ,chm.ClientID    
    ,InterviewTemplateText    
    ,InterviewTitleText    
    ,chm.IsActive     
    ,chm.IsDefault    
    ,umc.DisplayUserName as CreatedBy    
    ,CreatedDate=Convert(varchar(12),chm.CreatedDate,101)    
    ,umm.DisplayUserName as ModifiedBy    
    ,ModifiedDate=Convert(varchar(12),chm.ModifiedDate,101)    
       ,COUNT(0) over() AS TotalCount    
    ,TemplateType    
   FROM ClientInterviewTemplate chm WITH (NOLOCK)    
   INNER JOIN ClientMaster CM WITH (NOLOCK)    
    ON CM.ClientID=chm.ClientID    
   LEFT join usermaster  umc WITH(NOLOCK)    
    ON umc.UserID=chm.CreatedBy    
   LEFT join usermaster  umm WITH(NOLOCK)    
    ON umm.UserID=chm.ModifiedBy    
  where CHM.CompanyID=@CompanyID AND TemplateType=@TemplateType    
   AND chm.ClientID=ISNULL(@ClientID,CM.ClientID)       
   AND ((@IsActive=1 AND chm.IsActive=@IsActive) OR (@IsActive=0 AND 1=1))    
    AND (      
        ((@SearchString <> '' AND @SearchString IS NOT NULL)      
            AND InterviewTitleText LIKE '%' + @SearchString + '%')       
        OR ((@SearchString IS NULL OR @SearchString = '') AND (1 = 1))      
        )   
  ORDER BY    
        CASE WHEN @OrderBy = 'ModifiedDate' AND @SortBy = 0 THEN chm.ModifiedDate END ASC,      
        CASE WHEN @OrderBy = 'ModifiedDate' AND @SortBy = 1 THEN chm.ModifiedDate END DESC,      
        CASE WHEN @OrderBy = 'Title' AND @SortBy = 0 THEN InterviewTitleText END ASC,      
        CASE WHEN @OrderBy = 'Title' AND @SortBy = 1 THEN InterviewTitleText END DESC,      
        CASE WHEN @OrderBy IS NULL OR @OrderBy = '' THEN InterviewTitleText END ASC      
         
  Offset @firstRecord rows    
  FETCH NEXT @pageSize rows ONLY;    
    
  SET NOCOUNT OFF    
 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO

