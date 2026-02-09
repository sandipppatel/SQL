CREATE PROCEDURE [dbo].[Beta_usp_GetAll_CityMaster_ByStateIDs]    
 -- =============================================    
 -- Author  : Haresh Kyada    
 -- Create date : 06-09-2017     
 -- Description : Get All Record of dbo.CityMaster    
 --Parameters : Exec [Beta_usp_GetAll_CityMaster_ByStateIDs]     
 -- =============================================    
 @CompanyID tinyint=1    
 ,@PageNo INT = 1    
 ,@PageSize INT = 0    
 ,@SearchString VARCHAR(100) = NULL    
 ,@OrderBy VARCHAR(50) = 'CityName'    
 ,@SortBy BIT = 0 --Asc=0 ,desc=1  
 ,@StateIDs VARCHAR(MAX) = NULL  
AS  
BEGIN  
BEGIN TRY  
    SET NOCOUNT ON;  
  
    -- Handle PageSize  
    IF (@PageSize = 0)  
    BEGIN  
        SELECT @PageSize = COUNT(1) FROM CityMaster;  
    END  
  
    DECLARE @firstRecord INT;  
    SET @firstRecord = (@PageNo - 1) * @PageSize;  
  
    -- Split comma-separated StateIDs into a table  
    DECLARE @StateIDTable TABLE (StateID INT);  
  
    INSERT INTO @StateIDTable (StateID)  
    SELECT TRY_CAST(value AS INT)  
    FROM STRING_SPLIT(@StateIDs, ',')  
    WHERE TRY_CAST(value AS INT) IS NOT NULL;  
  
    -- Main query  
    SELECT   
        cm.CityID,  
        cm.CityName,  
        sm.StateName,  
        sm.StateShortName,  
        ctm.CountryName,  
        COUNT(1) OVER() AS TotalCount  
    FROM CityMaster cm  
    INNER JOIN StateMaster sm ON sm.StateID = cm.StateID  
    INNER JOIN CountryMaster ctm ON sm.CountryID = ctm.CountryID  
    WHERE sm.CompanyID = @CompanyID  
      AND (@StateIDs IS NULL OR sm.StateID IN (SELECT StateID FROM @StateIDTable))  
      AND (  
            (  
                @SearchString IS NOT NULL AND @SearchString <> ''   
                AND CityName LIKE '%' + @SearchString + '%'  
            )  
            OR (@SearchString IS NULL OR @SearchString = '')  
          )  
    ORDER BY  
        CASE WHEN @OrderBy = 'CityID' AND @SortBy = 0 THEN cm.CityID END ASC,  
        CASE WHEN @OrderBy = 'CityID' AND @SortBy = 1 THEN cm.CityID END DESC,  
        CASE WHEN @OrderBy = 'CityName' AND @SortBy = 0 THEN cm.CityName END ASC,  
        CASE WHEN @OrderBy = 'CityName' AND @SortBy = 1 THEN cm.CityName END DESC,  
        CASE WHEN @OrderBy = 'StateName' AND @SortBy = 0 THEN sm.StateName END ASC,  
        CASE WHEN @OrderBy = 'StateName' AND @SortBy = 1 THEN sm.StateName END DESC,  
        CASE WHEN @OrderBy = 'CountryName' AND @SortBy = 0 THEN ctm.CountryName END ASC,  
        CASE WHEN @OrderBy = 'CountryName' AND @SortBy = 1 THEN ctm.CountryName END DESC  
    OFFSET @firstRecord ROWS  
    FETCH NEXT @PageSize ROWS ONLY  
    OPTION (RECOMPILE);  
END TRY  
  
BEGIN CATCH  
    EXEC dbo.Usperrorhandling  
END CATCH  
END

GO

