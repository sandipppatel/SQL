CREATE VIEW [dbo].[vw_SC_LinkedServer_AddressDetail]
---------------------------------------------
--Auther : Haresh Kyada
--Desc -- Fetch the address details
---------------------------------------------
AS
SELECT      AM.AddressID,
			CM.CountryID,
			ZM.ZIPCodeID,
			SM.StateName + ' ('+ SM.StateShortName+')' as StateName,            
            CITYM.CityName + ', ' + SM.StateShortName  AS CityName,
			CITYM.CityName + ', ' + SM.StateShortName + ' ' + ZM.ZIPCode AS Zipcode,
			CM.CountryName
						
FROM            dbo.AddressMaster AS AM WITH(NOLOCK) INNER JOIN
                         dbo.ZIPCodeMaster AS ZM WITH(NOLOCK)  ON AM.ZIPCodeID = ZM.ZIPCodeID LEFT OUTER JOIN
                         dbo.CityMaster AS CITYM WITH(NOLOCK)  ON CITYM.CityID = ZM.CityID LEFT OUTER JOIN
                         dbo.StateMaster AS SM WITH(NOLOCK)  ON SM.StateID = CITYM.StateID LEFT OUTER JOIN
                         dbo.CountryMaster AS CM WITH(NOLOCK)  ON CM.CountryID = SM.CountryID

GO

