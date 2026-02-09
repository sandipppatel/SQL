CREATE VIEW [dbo].[Beta_vw_ZipcodeDetail]
AS  
SELECT  
      ZM.ZIPCodeID, 
      ZM.ZIPCode, 
      CITYM.CityID, 
      CITYM.CityName, 
      SM.StateID, 
      SM.StateName, 
      SM.StateShortName, 
      CM.CountryName,   
      CM.CountryShortName, 
      ZM.Latitude, 
      ZM.Longitude,  
      CITYM.CityName + ', ' + SM.StateShortName + ', ' + CM.CountryShortName AS MainAddress,   
      CITYM.CityName + ', ' + SM.StateShortName + ' ' + ZM.ZIPCode AS BaseAddress, 
      ZM.CompanyID,
      CM.CountryID  
FROM dbo.ZIPCodeMaster AS ZM 
LEFT OUTER JOIN dbo.CityMaster AS CITYM ON CITYM.CityID = ZM.CityID 
LEFT OUTER JOIN dbo.StateMaster AS SM ON SM.StateID = CITYM.StateID 
LEFT OUTER JOIN dbo.CountryMaster AS CM ON CM.CountryID = SM.CountryID

GO

