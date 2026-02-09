CREATE PROCEDURE [Beta_usp_GetAll_Requirement_MarketingNote]  
-- =============================================  
-- Author  : Shailesh Desai  
-- Create date : 29-03-2024  
-- Description : Get All Record of dbo.ViewMaster For Requirement Marketing Note  
--Parameters : Exec [Beta_usp_GetAll_Requirement_MarketingNote] 1,1,10,null,'ViewName',0,1  
-- =============================================  
 @CompanyID tinyint=1  
 ,@PageNo INT = 1  
 ,@PageSize INT = 0  
 ,@SearchString VARCHAR(100) = NULL  
 ,@OrderBy VARCHAR(50) = 'ViewName'  
 ,@SortBy BIT = 0 --Asc=0 ,desc=1  
 ,@CountryID INT = 0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @RequirementMarketingNoteID Varchar(1000) = NULL  
  SELECT @RequirementMarketingNoteID = KeyValue  from AppConfig WITH(NOLOCK) where KeyText='RequirementMarketingNote.ViewID' and CompanyID = @CompanyID  
  
  
  IF (@PageSize = 0)  
  BEGIN  
   SELECT @PageSize = Count(0)  
   FROM ViewMaster Where  CompanyID=@CompanyID  
  END  
  
  /* Check if Country comes under GDPR list - CAB # 9155  
   Desc. - If country id comes under list of GDPR countries, search string will update with GDPR and only GDPR template will return  
   Added by Nipul P. on April, 03 2023  
   Start Here  
  */   
  DECLARE @GDPRCountry TABLE (CountryID INT);  
    
  INSERT INTO @GDPRCountry(CountryID)  
  SELECT DISTINCT CountryID FROM CountryMaster WITH (NOLOCK) WHERE CountryID NOT IN (1,2,4,6,8) -- Non GDPR Country  
  --IN (3,5,7,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32) -- GDPR Country  
  
  IF (@CountryID = 0)  
   BEGIN  
    SET @CountryID = 1  
   END  
  
  IF EXISTS (SELECT * FROM @GDPRCountry WHERE CountryID = @CountryID)   
  BEGIN  
     SET @SearchString = 'GDPR'  
  END  
  /* Check if Country comes under GDPR list - CAB # 9155   
   Added by Nipul P. on April, 03 2023  
   End Here  
   */  
  
  DECLARE @firstRecord INT  
  
  SET @firstRecord = (@pageNo - 1) * @pageSize  
  
  SELECT ViewID  
   ,ViewName  
   ,ViewPath  
   ,ViewContent  
   ,ViewScope  
   ,CAT.ClientAccountName  
   ,TM.TemplateTypeText  
   ,tm.TemplateTypeID  
   ,cat.ClientAccountTypeID  
   ,COUNT(0) over() AS TotalCount  
  FROM ViewMaster VM WITH(NOLOCK)  
   INNER JOIN ClientAccountType CAT WITH(NOLOCK)  
    ON CAT.ClientAccountTypeID=VM.ClientAccountTypeID  
   LEFT JOIN TemplateTypeMaster TM WITH(NOLOCK)  
    ON TM.TemplateTypeID=VM.TemplateTypeID  
  WHERE VM.CompanyID=@CompanyID AND (  
    (  
    (@SearchString <> '' AND @SearchString IS NOT NULL AND @SearchString = 'GDPR')  
    AND (ViewName LIKE '%' + @SearchString + '%' OR ViewPath LIKE '%' + @SearchString + '%')  
    )   
   OR ((@SearchString IS NULL OR @SearchString = '')  
    AND (1 = 1) AND ViewID IN(SELECT Data FROM DBO.Split(@RequirementMarketingNoteID, ','))  
    ))  
  ORDER BY  ViewName DESC   
  Offset @firstRecord rows  
  
  FETCH NEXT @pageSize rows ONLY  
  OPTION (RECOMPILE);  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

