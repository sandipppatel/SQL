
  
CREATE PROCEDURE [Usp_SC_GetAll_CityStateMaster_HiringManager]  
---- =============================================  
---- Author  : Ravisha  
---- Create date : 27 June 2024   
---- Description : Get All Record of City and statemaster client wise  
---- Parameters : Exec Usp_GetAll_CityStateMaster_HiringManager  
---- =============================================  
@SearchString VARCHAR(100)    = NULL,  
@ClientID INT = 0
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
DECLARE @Table TABLE(CityID INT, CityName VARCHAR(100));  
     
      WITH CTE AS (  
        SELECT DISTINCT CONCAT(LTRIM(RTRIM(RAD.CityName)),', ',LTRIM(RTRIM(RAD.StateShortName)),' ', LTRIM(RTRIM(RAD.CountryShortName))) AS CityStateName     
         ,RAD.CityID  
        FROM vw_SC_AddressDetail RAD WITH(NOLOCK)   
        INNER JOIN ClientHiringManagerContactTxn CHM WITH(NOLOCK) ON RAD.AddressID=CHM.AddressID   
   INNER JOIN ClientHiringManagerMaster CHHM WITH(NOLOCK) ON CHHM.ClientHiringManagerID=CHM.ClientHiringManagerID   
   AND CHHM.ClientID = ISNULL(@ClientID,0)  
   WHERE LEN(ISNULL(RAD.CityName,'-')) > 1  
       )  
  
       INSERT INTO @Table (CityID,CityName)  
      SELECT CityID,CityStateName FROM CTE   
  
  IF(@SearchString <> '' AND @SearchString IS NOT NULL)  
    BEGIN  
     select DISTINCT CityName , CityID ,COUNT(0) OVER () AS TotalCount FROM @Table  
        WHERE CityName LIKE '%' + @SearchString + '%'  
        ORDER BY CityName ASC  
    END  
ELSE  
    BEGIN  
    select DISTINCT CityName , CityID ,COUNT(0) OVER () AS TotalCount FROM @Table  
        ORDER BY CityName ASC  
    END;  
  
END TRY  
  
 BEGIN CATCH  
  EXEC dbo.uspErrorHandling  
 END CATCH;  
END

GO

