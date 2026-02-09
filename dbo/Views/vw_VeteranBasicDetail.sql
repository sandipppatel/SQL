CREATE VIEW [dbo].[vw_VeteranBasicDetail]
AS
SELECT        dbo.VeteranUserMaster.UserID, dbo.VeteranUserMaster.OtherEmail, dbo.VeteranUserMaster.FirstName, dbo.VeteranUserMaster.LastName, 
                         dbo.VeteranUserMaster.CellPhone, dbo.VeteranUserMaster.CreatedDate, dbo.ZIPCodeMaster.ZIPCode, 
                         dbo.ZIPCodeMaster.Latitude, dbo.ZIPCodeMaster.Longitude, dbo.CityMaster.CityName, dbo.StateMaster.StateShortName, dbo.StateMaster.StateName, 
                         dbo.VeteranUserMaster.VeteranUserID, dbo.AddressMaster.Address1
FROM            dbo.VeteranUserMaster INNER JOIN
                         dbo.VeteranUserAddress ON dbo.VeteranUserMaster.VeteranUserID = dbo.VeteranUserAddress.VeteranUserID INNER JOIN
                         dbo.AddressMaster ON dbo.VeteranUserAddress.AddressID = dbo.AddressMaster.AddressID INNER JOIN
                         dbo.ZIPCodeMaster ON dbo.AddressMaster.ZIPCodeID = dbo.ZIPCodeMaster.ZIPCodeID INNER JOIN
                         dbo.CityMaster ON dbo.ZIPCodeMaster.CityID = dbo.CityMaster.CityID INNER JOIN
                         dbo.StateMaster ON dbo.CityMaster.StateID = dbo.StateMaster.StateID



--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

GO

