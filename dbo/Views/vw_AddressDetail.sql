

CREATE VIEW [dbo].[vw_AddressDetail]
AS
SELECT AM.AddressID, AM.Address1, AM.Address2, ZM.ZIPCodeID, ZM.ZIPCode, CITYM.CityID, CITYM.CityName, SM.StateID, SM.StateName, SM.StateShortName, RG.RegionName
,FullAddress=(CASE WHEN AM.Address1 IS NULL THEN '' ELSE AM.Address1 + ',' END) + 
			(CASE WHEN CITYM.CityName IS NULL THEN '' ELSE CITYM.CityName + ',' END) +
			(CASE WHEN SM.StateShortName IS NULL THEN '' ELSE SM.StateShortName + ','  END)+
			(CASE WHEN ZM.ZIPCode IS NULL THEN '' ELSE ZM.ZIPCode  END),
		MainAddress=CITYM.CityName+','+sm.StateShortName,
		BaseAddress=CITYM.CityName+','+sm.StateShortName +' '+zm.ZIPCode,
		Sm.CountryID,
		ZM.Latitude,
		Zm.Longitude
FROM   dbo.AddressMaster AS AM WITH(NOLOCK) INNER JOIN
                  dbo.ZIPCodeMaster AS ZM WITH(NOLOCK) ON AM.ZIPCodeID = ZM.ZIPCodeID LEFT OUTER JOIN
                  dbo.CityMaster AS CITYM WITH(NOLOCK) ON CITYM.CityID = ZM.CityID LEFT OUTER JOIN
                  dbo.StateMaster AS SM WITH(NOLOCK) ON SM.StateID = CITYM.StateID LEFT JOIN 
			   dbo.RegionMaster AS RG WITH(NOLOCK) ON RG.RegionID = SM.RegionID

GO

