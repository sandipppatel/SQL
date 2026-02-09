
CREATE VIEW [dbo].[vw_SC_RequirementLocation]
AS
SELECT        TOP (100) PERCENT RM.RequirementID, ISNULL(SM.StateID, 0) AS StateID, AM.AddressID, SM.CountryID
FROM            dbo.RequirementMaster AS RM WITH (NOLOCK) LEFT OUTER JOIN
                         dbo.RequirementLocation AS RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID LEFT OUTER JOIN
                         dbo.AddressMaster AS AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID LEFT OUTER JOIN
                         dbo.ZIPCodeMaster AS ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID LEFT OUTER JOIN
                         dbo.CityMaster AS CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID LEFT OUTER JOIN
                         dbo.StateMaster AS SM WITH (NOLOCK) ON CM.StateID = SM.StateID

GO

