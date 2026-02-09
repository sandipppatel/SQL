CREATE VIEW [dbo].[vw_SC_Candidate_Address]
AS
SELECT CCT.CandidateID, ZM.ZIPCodeID, ZM.ZIPCode, CITYM.CityID, CITYM.CityName, SM.StateID, SM.StateName, SM.StateShortName, AM.Address1, SM.CountryID
FROM     dbo.CandidateContactTxn AS CCT LEFT OUTER JOIN
                  dbo.AddressMaster AS AM ON AM.AddressID = CCT.AddressID LEFT OUTER JOIN
                  dbo.ZIPCodeMaster AS ZM ON AM.ZIPCodeID = ZM.ZIPCodeID LEFT OUTER JOIN
                  dbo.CityMaster AS CITYM ON CITYM.CityID = ZM.CityID LEFT OUTER JOIN
                  dbo.StateMaster AS SM ON SM.StateID = CITYM.StateID

GO

