 CREATE VIEW [dbo].[vw_SC_AdminHeader_RequirementLocation]    
/*    
    Created By : Ravisha  
    Created Date: 25 Apr 2024    
    Description : Generic view for Dashboard    
       
*/    
AS    
SELECT        TOP (100) PERCENT RM.RequirementID, ISNULL(CM.CityID, 0) AS CityID, CM.CityName AS City, ISNULL(SM.StateID, 0) AS StateID, SM.StateShortName, SM.StateName AS State, SM.CountryID, COM.CountryShortName,     
                         COM.CountryName, AM.AddressID, ZCM.ZIPCodeID, ZCM.ZIPCode, ZCM.Latitude, ZCM.Longitude, AM.Address1,    
        RL.RequirementLocationID, AM.Address2    
FROM            dbo.RequirementMaster AS RM WITH (NOLOCK) LEFT OUTER JOIN    
                         dbo.RequirementLocation AS RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID LEFT OUTER JOIN    
                         dbo.AddressMaster AS AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID LEFT OUTER JOIN    
                         dbo.ZIPCodeMaster AS ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID LEFT OUTER JOIN    
                         dbo.CityMaster AS CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID LEFT OUTER JOIN    
                         dbo.StateMaster AS SM WITH (NOLOCK) ON CM.StateID = SM.StateID LEFT OUTER JOIN    
                         dbo.CountryMaster AS COM WITH (NOLOCK) ON COM.CountryID = SM.CountryID

GO

