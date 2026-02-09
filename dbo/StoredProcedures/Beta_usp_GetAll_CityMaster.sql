
--select * from PortalNameMaster where PortalNameText = 'HireNYC'
--insert into AppConfig(KeyText,KeyValue,CompanyID,Description) Values('PortalName.HireNYC',15782,1,'Portal to manage HireNYC') 
--insert into AppConfig(KeyText,KeyValue,CompanyID,Description) Values('HireNYC.Email','hirenyc@rangam.com',1,'mail to receive Candidates from HireNYC') 
--sp_helptext Beta_usp_GetAll_CityMaster

  
  
  
CREATE PROCEDURE [Beta_usp_GetAll_CityMaster]  
 -- =============================================  
 -- Author  : Haresh Kyada  
 -- Create date : 06-09-2017   
 -- Description : Get All Record of dbo.CityMaster  
 --Parameters : Exec [Usp_GetAll_CityMaster]   
 -- =============================================  
 --Update History :-                            
------------------------------------------------------------------------------------------------------                            
--SrNo.     UpdatedDate                 UpdatedBy           Description                            
--1         18-Dec-2025					Aravindhan. R    Added StateID Column
------------------------------------------------------------------------------------------------------   
 @CompanyID tinyint=1  
 ,@PageNo INT = 1  
 ,@PageSize INT = 0  
 ,@SearchString VARCHAR(100) = NULL  
 ,@OrderBy VARCHAR(50) = 'CityName'  
 ,@SortBy BIT = 0 --Asc=0 ,desc=1  
 ,@StateID INT=0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  IF (@PageSize = 0)  
  BEGIN  
   SELECT @PageSize = Count(0)  
   FROM CityMaster  
  END  
  
  DECLARE @firstRecord INT  
  
  SET @firstRecord = (@pageNo - 1) * @pageSize  
  
  SELECT cm.CityID  
   ,cm.CityName  
   ,sm.StateName   
   ,sm.StateShortName
   ,sm.StateID
   ,ctm.CountryName  
   ,COUNT(0) over() AS TotalCount  
  FROM CityMaster cm  
  inner join StateMaster sm on sm.StateID=cm.StateID  
  inner join CountryMaster ctm on sm.CountryID=ctm.CountryID  
  WHERE SM.CompanyID=@CompanyID   
  AND ( ((@StateID<>0 and sm.StateID=@StateID) or (@StateID=0 and 1=1))  
  AND  
   ( (  
    (  
     @SearchString <> ''  
     AND @SearchString IS NOT NULL  
     )  
    AND CityName LIKE   '%' + @SearchString + '%'  
      
   OR (  
    (  
     @SearchString IS NULL  
     OR @SearchString = ''  
     )  
    AND (1 = 1)  
    ))))  
  ORDER BY CASE   
    WHEN @OrderBy = 'CityID'  
     AND @SortBy = 0  
     THEN cm.CityID  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'CityID'  
     AND @SortBy = 1  
     THEN cm.CityID  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'CityName'  
     AND @SortBy = 0  
     THEN cm.CityName  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'CityName'  
     AND @SortBy = 1  
     THEN cm.CityName  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'StateName'  
     AND @SortBy = 0  
     THEN sm.StateName  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'StateName'  
     AND @SortBy = 1  
     THEN sm.StateName  
    END DESC   
   ,CASE   
    WHEN @OrderBy = 'CountryName'  
     AND @SortBy = 0  
     THEN ctm.CountryName  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'CountryName'  
     AND @SortBy = 1  
     THEN ctm.CountryName  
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

