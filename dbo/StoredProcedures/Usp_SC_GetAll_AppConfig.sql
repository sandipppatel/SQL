  
CREATE PROCEDURE [Usp_SC_GetAll_AppConfig]    
 -- =============================================    
 -- Author: Haresh Kyada    
 -- Create date : 05/11/2022    
 -- Description : Get All App config with filter     
 -- Parameters : Exec [Usp_SC_GetAll_AppConfig] 1,20,0,1,NULL,'keytext',0    
 -- =============================================    
@PageNo INT=0    
,@PageSize INT=0    
,@ClientID INT =NULL    
,@CompanyID INT=0    
,@SearchText VARCHAR(100)=NULL    
,@OrderBy VARCHAR(20) = 'KeyText'    
,@SortBy BIT = 0 --Asc=0 ,desc=1    
AS    
BEGIN    
 BEGIN TRY    
  DECLARE @ID INT=0;    
  DECLARE @firstRecord INT;      
    
  IF(@CompanyID=0)    
   BEGIN    
    SET @CompanyID=1    
   END    
  IF @PageSize IS NULL    
   BEGIN    
    SET @PageSize = 20;    
            END;    
  SET @firstRecord = (@PageNo - 1) * @PageSize;    
      
  SELECT KeyID    
   ,KeyText    
   ,KeyValue    
   ,AC.ClientID    
   ,CM.ClientName    
   ,AC.CompanyID    
   ,AC.Description    
   ,Com.CompanyName
   ,TotalCount=COUNT(0) OVER()    
  FROM AppConfig AC WITH(NOLOCK)     
  LEFT JOIN ClientMaster CM WITH(NOLOCK)    
   ON CM.ClientID=AC.ClientID    
 LEFT JOIN CompanyMaster Com WITH(NOLOCK)
	ON Com.CompanyID=AC.CompanyID
  WHERE ((@ClientID>0 AND AC.ClientID=@ClientID)    
    OR(@ClientID=0 AND 1=1))    
   AND((@SearchText IS NULL AND 1=1)    
    OR(@SearchText IS NOT NULL AND (KeyText like '%'+@SearchText+'%') OR CM.ClientName like '%'+@SearchText+'%'))    
    ORDER BY   CASE     
    WHEN @OrderBy = 'KeyText'    
     AND @SortBy = 0    
     THEN KeyText    
    END ASC    
   ,CASE     
    WHEN @OrderBy = 'KeyText'    
     AND @SortBy = 1    
     THEN KeyText    
    END DESC     
    ,CASE     
    WHEN @OrderBy = 'KeyValue'    
     AND @SortBy = 0    
     THEN KeyValue    
    END ASC    
   ,CASE     
    WHEN @OrderBy = 'KeyValue'    
     AND @SortBy = 1    
     THEN KeyValue    
    END DESC        
   Offset @firstRecord rows    
   FETCH NEXT @pageSize rows ONLY    
            SET NOCOUNT OFF;    
 END TRY    
 BEGIN CATCH    
  EXEC dbo.Usperrorhandling    
 END CATCH;    
END

GO

