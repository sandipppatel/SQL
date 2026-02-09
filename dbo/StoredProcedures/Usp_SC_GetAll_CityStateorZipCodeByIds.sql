CREATE PROCEDURE[Usp_SC_GetAll_CityStateorZipCodeByIds]        
-- =============================================        
-- Author  : Suchit Khunt        
-- Create date : 01/06/2021        
-- Description : Get All Record of dbo.CityMaster or StateMaster or ZIPCodeMaster        
--Parameters : Exec [Usp_SC_GetAll_CityStateorZipCodeByIds] '20943','38',null,'1'         
-- =============================================        
@CityIds VARCHAR(100) = NULL,        
@StateIds VARCHAR(100) = NULL,        
@ZipCodeIds VARCHAR(100) = NULL,        
@CountryIds VARCHAR(2000) = NULL        
AS        
BEGIN        
 BEGIN TRY        
  SET NOCOUNT ON;       
        
  CREATE TABLE #tmpLocation(ID VARCHAR(20),Name VARCHAR(100))      
      
  IF @CityIds LIKE '%[a-zA-Z]%'  -- Check if the string contains letters (assumes city names)      
 BEGIN      
  INSERT INTO #tmpLocation(ID,Name)      
  SELECT TOP 50        
     CONCAT('c-', CAST(CM.CityID AS VARCHAR(20))) AS ID,        
     CONCAT(CM.CityName, ', ', SM.StateShortName) AS Name        
  FROM CityMaster CM WITH (NOLOCK)        
  INNER JOIN StateMaster SM WITH (NOLOCK)        
   ON SM.StateID = CM.StateID        
  INNER JOIN CountryMaster c WITH (NOLOCK)        
   ON SM.CountryID = c.CountryID        
  WHERE CONCAT(CM.CityName, ', ', SM.StateShortName) IN (SELECT value FROM STRING_SPLIT(@CityIds, '#'))       
 END      
 -- Case 2: If the parameter is City IDs      
ELSE       
 BEGIN      
  INSERT INTO #tmpLocation(ID,Name)      
  SELECT TOP 50        
     CONCAT('c-', CAST(CM.CityID AS VARCHAR(20))) AS ID,        
     CONCAT(CM.CityName, ', ', SM.StateShortName) AS Name        
  FROM CityMaster CM WITH (NOLOCK)        
  INNER JOIN StateMaster SM WITH (NOLOCK)        
   ON SM.StateID = CM.StateID        
  INNER JOIN CountryMaster c WITH (NOLOCK)        
   ON SM.CountryID = c.CountryID        
  WHERE CM.CityID IN (SELECT CAST(value AS INT) FROM STRING_SPLIT(@CityIds, ','))      
 END      
      
 IF @StateIds LIKE '%[a-zA-Z]%'  -- Check if the string contains letters (assumes city names)      
  BEGIN      
   INSERT INTO #tmpLocation(ID,Name)      
   SELECT TOP 50        
    CONCAT('s-', CAST(sm.StateID AS VARCHAR(20))) AS ID        
     ,CONCAT(sm.StateName, ' ', '(', sm.StateShortName, ')') AS Name        
   FROM StateMaster sm WITH (NOLOCK)        
     INNER JOIN CountryMaster c WITH (NOLOCK)        
      ON sm.CountryID = c.CountryID        
     WHERE CONCAT(sm.StateName, ' ', '(', sm.StateShortName, ')')  IN (SELECT value FROM STRING_SPLIT(@StateIds, '#'))      
     AND (@CountryIds=0 OR  c.CountryID IN (SELECT  Data FROM [dbo].[Udf_SC_Split](@CountryIds, ',')));        
  END      
  -- Case 2: If the parameter is City IDs      
 ELSE       
  BEGIN      
   INSERT INTO #tmpLocation(ID,Name)      
   SELECT TOP 50        
   CONCAT('s-', CAST(sm.StateID AS VARCHAR(20))) AS ID        
    ,CONCAT(sm.StateName, ' ', '(', sm.StateShortName, ')') AS Name       
   FROM StateMaster sm WITH (NOLOCK)        
   INNER JOIN CountryMaster c WITH (NOLOCK)        
    ON sm.CountryID = c.CountryID        
   WHERE SM.StateID In (SELECT value FROM STRING_SPLIT(@StateIds, ','))       
    AND (@CountryIds=0 OR  c.CountryID IN (SELECT  Data FROM [dbo].[Udf_SC_Split](@CountryIds, ',')));      
  END      
        
 INSERT INTO #tmpLocation(ID,Name)      
 SELECT TOP 50          
  CONCAT('z-', CAST(ZCM.ZIPCodeID AS VARCHAR(20))) AS ID        
  ,CONCAT(CM.CityName, ', ', SM.StateShortName, ' ',  ZCM.ZIPCode) AS Name          
   FROM ZIPCodeMaster ZCM WITH (NOLOCK)        
   INNER JOIN CityMaster CM WITH (NOLOCK)        
    ON CM.CityID = ZCM.CityID        
   INNER JOIN StateMaster SM WITH (NOLOCK)        
    ON SM.StateID = CM.StateID        
   INNER JOIN CountryMaster c WITH (NOLOCK)        
    ON SM.CountryID = c.CountryID        
   WHERE ZCM.ZIPCodeid In (SELECT value FROM STRING_SPLIT(@ZipCodeIds, ','))        
   AND (@CountryIds=0 OR c.CountryID IN (SELECT        
  Data        
    FROM [dbo].[Udf_SC_Split](@CountryIds, ',')));       
      
   select * from #tmpLocation      
   DROP TABLE #tmpLocation      
 END TRY        
 BEGIN CATCH        
  EXEC dbo.Usperrorhandling;        
 END CATCH;        
END;

GO

