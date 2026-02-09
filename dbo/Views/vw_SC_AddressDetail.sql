CREATE VIEW [dbo].[vw_SC_AddressDetail]
 WITH SCHEMABINDING
AS
SELECT        AM.AddressID, AM.Address1, AM.Address2, ZM.ZIPCodeID, ZM.ZIPCode, CITYM.CityID, CITYM.CityName, SM.StateID, 
             SM.StateName, SM.StateShortName,
			  CM.CountryName, CM.CountryID, 
                         CM.CountryShortName, ZM.Latitude, ZM.Longitude, (CASE WHEN AM.Address1 IS NULL THEN '' ELSE AM.Address1 + ', ' END) + (CASE WHEN CITYM.CityName IS NULL THEN '' ELSE CITYM.CityName + ', ' END) 
                         + (CASE WHEN SM.StateShortName IS NULL THEN '' ELSE SM.StateShortName + ' ' END) + (CASE WHEN ZM.ZIPCode IS NULL THEN '' ELSE ZM.ZIPCode END) AS FullAddress, 
                         CITYM.CityName + ', ' + SM.StateShortName + ', ' + CM.CountryShortName AS MainAddress, CITYM.CityName + ', ' + SM.StateShortName + ' ' + ZM.ZIPCode AS BaseAddress, ZM.CompanyID
FROM            dbo.AddressMaster AS AM INNER JOIN
                         dbo.ZIPCodeMaster AS ZM ON AM.ZIPCodeID = ZM.ZIPCodeID LEFT OUTER JOIN
                         dbo.CityMaster AS CITYM ON CITYM.CityID = ZM.CityID LEFT OUTER JOIN
                         dbo.StateMaster AS SM ON SM.StateID = CITYM.StateID LEFT OUTER JOIN
                         dbo.CountryMaster AS CM ON CM.CountryID = SM.CountryID

GO

