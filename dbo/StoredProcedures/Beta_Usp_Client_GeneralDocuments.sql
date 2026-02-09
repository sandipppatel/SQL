
 CREATE PROCEDURE [Beta_Usp_Client_GeneralDocuments]      
 /*      
Author  : Sweta Rana      
Created On : 30/10/2018      
Description : Client Usp_Client_GeneralDocuments...............      
Parameters :      
   EXEC  [dbo].[Usp_Client_GeneralDocuments]      
    @ClientID=190,      
          
          
EXEC  [dbo].[Beta_Usp_Client_GeneralDocuments]      
    @PageNo  = 3      
    ,@PageSize  = 2      
    ,@ClientID=115       
*/      
/*      
Modified BY : Sweta Rana      
Date : 5-11-2018      
Reason : Add paramter Company id      
      
Modified BY : Hrishikesh Nangare      
Date : 21-10-2024      
Reason : Got error ambiguous column name 'CreatedDate'. Changed select statement, CreatedDate to CGD.CreatedDate.      
      
*/      
  @PageNo INT = 1      
 ,@PageSize INT = 10      
 ,@ClientID int =null      
 ,@DocumentType int =0      
 ,@SearchString VARCHAR(100) = NULL      
 ,@OrderBy VARCHAR(50) = 'ClientGeneralDocumentID'      
 ,@SortBy BIT = 0 --Asc=0 ,desc=1      
 ,@CompanyID tinyint=1      
       
AS      
BEGIN      
 BEGIN TRY      
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED      
  SET NOCOUNT ON      
      
      
  DECLARE @firstRecord INT      
  if(@PageSize=0)      
  begin      
   Select @PageSize = count(0) from ClientGeneralDocument WITH(NOLOCK) where CompanyID = @CompanyID      
         
   AND (      
    (@DocumentType=0 AND (DocumentType IN(1,2)--HR,Contract // 10/06/2021 Removed PlayBook When Document Type =0 , PlayBook New Tab        
     OR DocumentType IS NULL)         
    )      
    OR (@DocumentType>0 AND DocumentType=@DocumentType)      
   )      
   if(@PageSize=0)      
   BEGIN      
    SET @PageSize = 10      
   END      
  end      
      
  SET @firstRecord = (@pageNo - 1) * @pageSize      
      
        
  SELECT ClientGeneralDocumentID      
     ,FileDocument      
     ,FileType      
     ,FileExtension      
     ,[FileName]      
     ,[Description]      
     ,ClientID      
     ,UM.DisplayUserName UserName       
     ,CGD.CreatedDate       
     ,DocumentType      
     ,Count(1)Over() as TotalCount         
  FROM ClientGeneralDocument CGD WITH (NOLOCK)      
    INNER JOIN UserMaster UM WITH(NOLOCK) ON CGD.CreatedBy = UM.UserID      
  WHERE ClientID=@ClientID AND CGD.CompanyID= @CompanyID      
  AND (      
    (@DocumentType=0 AND (DocumentType IN(1,2)--HR,Contract // 10/06/2021 Removed PlayBook When Document Type =0 , PlayBook New Tab        
     OR DocumentType IS NULL)         
    )      
    OR (@DocumentType>0 AND DocumentType=@DocumentType)      
   )      
  AND (      
    (      
     @SearchString <> ''      
     AND @SearchString IS NOT NULL      
     )      
    AND (FileName LIKE '%' + @SearchString + '%' OR Description LIKE '%' + @SearchString + '%')    
          
   OR       
    (     
    ( @SearchString IS NULL     
     OR @SearchString = ''  )    
     AND 1 = 1      
   ))    
  ORDER BY ClientGeneralDocumentID DESC Offset @firstRecord rows      
  FETCH NEXT @pageSize rows ONLY;      
      
  SET NOCOUNT OFF      
 END TRY      
      
 BEGIN CATCH      
  EXEC uspErrorHandling      
 END CATCH;      
END

GO

