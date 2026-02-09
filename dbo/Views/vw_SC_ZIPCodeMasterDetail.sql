





CREATE VIEW [dbo].[vw_SC_ZIPCodeMasterDetail]
AS
SELECT ZM.ZIPCodeID, ZM.ZIPCode, CITYM.CityID, CITYM.CityName, SM.StateID, SM.StateName, SM.StateShortName , CM.CountryName,CM.CountryShortName, CM.CountryID,
ZM.Timezone,ZM.DaylightSaving,ZM.Latitude,ZM.Longitude
FROM   dbo.ZIPCodeMaster AS ZM INNER JOIN
                  dbo.CityMaster AS CITYM ON CITYM.CityID = ZM.CityID INNER JOIN
                  dbo.StateMaster AS SM ON SM.StateID = CITYM.StateID INNER JOIN
				  dbo.CountryMaster AS CM ON CM.CountryID = SM.CountryID

GO

