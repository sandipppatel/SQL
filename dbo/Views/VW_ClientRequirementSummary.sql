CREATE VIEW [dbo].[VW_ClientRequirementSummary]
AS
SELECT        dbo.ClientMaster.ClientID, dbo.ClientMaster.ClientName, dbo.RequirementMaster.RequirementID, dbo.RequirementMaster.RequirementCode, 
                         dbo.JobTitleMaster.JobTitleText, dbo.RequirementMaster.RequirementOpenDate, 
					[dbo].[udf_StripHTML](dbo.RequirementMaster.RequirementJobDescription) RequirementJobDescription, 
                         dbo.Beta_vw_AddressDetail.CityName, dbo.Beta_vw_AddressDetail.StateShortName, dbo.Beta_vw_AddressDetail.ZIPCode, dbo.StatusMaster.StatusName
FROM            dbo.ClientMaster INNER JOIN
                         dbo.RequirementMaster ON dbo.ClientMaster.ClientID = dbo.RequirementMaster.ClientID INNER JOIN
                         dbo.RequirementLocation ON dbo.RequirementMaster.RequirementID = dbo.RequirementLocation.RequirementID INNER JOIN
                         dbo.RequirementStatusTxn ON dbo.RequirementMaster.RequirementID = dbo.RequirementStatusTxn.RequirementID INNER JOIN
                         dbo.StatusMaster ON dbo.RequirementStatusTxn.StatusID = dbo.StatusMaster.StatusID INNER JOIN
                         dbo.JobTitleMaster ON dbo.RequirementMaster.JobTitleID = dbo.JobTitleMaster.JobTitleID INNER JOIN
                         dbo.Beta_vw_AddressDetail ON dbo.RequirementLocation.AddressID = dbo.Beta_vw_AddressDetail.AddressID

GO

