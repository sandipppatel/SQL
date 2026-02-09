  
CREATE PROCEDURE [Usp_SC_Get_CountryState_ByShortName]   
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 14-02-2025  
-- Description: Get country and state by shortname  
-- EXEC  Usp_SC_Get_CountryState_ByShortName 'IN', 'GJ'  
-- =============================================  
@CountryShortName AS VARCHAR(3),  
@StateShortName AS VARCHAR(4)  
AS  
BEGIN  
 SET NOCOUNT ON;  
 BEGIN TRY  
  DECLARE @CountryID AS INT = 0;  
  DECLARE @StateID AS INT = 0;  
  DECLARE @CountryName AS NVARCHAR(500) = '';  
  DECLARE @StateName AS NVARCHAR(500) = '';  
  
  SELECT TOP 1  
   @CountryID = CountryID  
     ,@CountryName = CountryName  
  FROM CountryMaster  
  WHERE CountryShortName = @CountryShortName;  
  
  SELECT TOP 1  
   @StateID = StateID  
     ,@StateName = StateName  
  FROM StateMaster  
  WHERE StateShortName = @StateShortName  
  AND CountryID = @CountryID;  
  
  
  SELECT  
   @CountryID AS CountryID  
     ,@CountryName AS CountryName  
     ,@StateID AS StateID  
     ,@StateName AS StateName  
     ,@CountryShortName AS CountryShortName  
     ,@StateShortName AS StateShortName;  
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling;  
 END CATCH;  
 SET NOCOUNT OFF;  
END

GO

