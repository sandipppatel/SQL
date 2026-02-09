
CREATE PROCEDURE [Usp_SC_GetAll_CountryCityStateZipCode]  
-- =============================================  
-- Author  : Suchit Khunt  
-- Create date : 20/09/2022  
-- Description : Get All Record of dbo.CountryMaster or dbo.CityMaster or StateMaster or ZIPCodeMaster  
-- Parameters : Exec Usp_SC_GetAll_CountryCityStateZipCode 'somer'  
/* History ----------------  
Name  Date   Description  
Suchit  27-09-22  ZipcodeID added  
Aravindhan  18-Dec-2023  Brackets removed on suggesting cityname  
  
*/  
-- =============================================  
@Search VARCHAR(100) = NULL,  
@CountryIds VARCHAR(2000) = NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  SELECT TOP 20  
   CONCAT('cn-', CAST(C.CountryID AS VARCHAR(20))) AS ID  
     ,C.CountryName AS Name    
  FROM CountryMaster C WITH (NOLOCK)     
  WHERE C.CountryName LIKE @Search  + '%'  
  UNION ALL  
  SELECT TOP 20  
   CONCAT('c-', CAST(CM.CityID AS VARCHAR(20))) AS ID  
      --,CONCAT(CM.CityName, ' (', CM.CityName, ', ', SM.StateShortName, ')') AS Name --New jer new jer, NJ  
   ,CONCAT(CM.CityName, ', ', SM.StateShortName) AS Name  
  FROM CityMaster CM WITH (NOLOCK)  
  INNER JOIN StateMaster SM WITH (NOLOCK)  
   ON SM.StateID = CM.StateID  
  INNER JOIN CountryMaster c WITH (NOLOCK)  
   ON SM.CountryID = c.CountryID  
  WHERE CM.CityName LIKE @Search + '%'  
    
  UNION ALL  
  SELECT TOP 20  
   CONCAT('s-', CAST(sm.StateID AS VARCHAR(20))) AS ID  
     ,CONCAT(sm.StateName, ' ', '(', sm.StateShortName, ')') AS Name  
  FROM StateMaster sm WITH (NOLOCK)  
  INNER JOIN CountryMaster c WITH (NOLOCK)  
   ON sm.CountryID = c.CountryID  
  WHERE StateName LIKE @Search + '%'  
    
  UNION ALL  
  SELECT TOP 20    
   CONCAT('z-', CAST(ZCM.ZIPCodeID AS VARCHAR(20))) AS ID  
   ,CONCAT(CM.CityName, ', ', SM.StateShortName, ' ',  ZCM.ZIPCode) AS Name   
  FROM ZIPCodeMaster ZCM WITH (NOLOCK)  
  INNER JOIN CityMaster CM WITH (NOLOCK)  
   ON CM.CityID = ZCM.CityID  
  INNER JOIN StateMaster SM WITH (NOLOCK)  
   ON SM.StateID = CM.StateID  
  INNER JOIN CountryMaster c WITH (NOLOCK)  
   ON SM.CountryID = c.CountryID  
  WHERE ZCM.ZIPCode LIKE @Search + '%'  ;  
 END TRY  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling;  
 END CATCH;  
END;

GO

