CREATE VIEW [dbo].[vw_ZIPCodeMasterDetail]
AS
SELECT ZM.ZIPCodeID, ZM.ZIPCode, CITYM.CityID, CITYM.CityName, SM.StateID, SM.StateName, SM.StateShortName , CM.CountryName,CM.CountryShortName,ZM.CompanyID,CM.CountryID
FROM   dbo.ZIPCodeMaster AS ZM LEFT OUTER JOIN
                  dbo.CityMaster AS CITYM ON CITYM.CityID = ZM.CityID LEFT OUTER JOIN
                  dbo.StateMaster AS SM ON SM.StateID = CITYM.StateID LEFT OUTER JOIN
				  dbo.CountryMaster AS CM ON CM.CountryID = SM.CountryID

GO

