    
    
CREATE PROCEDURE [Usp_SC_Get_GetReqDetailsForHireNYC]          
-- =============================================          
-- Author  : Aravindhan. R        
-- Create date : 02-Dec-2025         
-- Description : Get Selected requirement details to share with HireNYC        
-- exec Usp_SC_Get_GetReqDetailsForHireNYC '131701',1341          
        
-- =============================================          
 @RequirementIDs varchar(max)=null,          
 @UserID int          
AS          
BEGIN          
 BEGIN TRY          
  SET NOCOUNT ON;          
  Declare @EmailTo  varchar(max)         
          
  DECLARE @tblType TABLE          
        (          
          rowId INT,          
          RequirementID INT          
        )          
          
  INSERT INTO @tblType          
  SELECT *          
  FROM DelimitedSplit8K(@RequirementIDs, ',')          
          
 select EmailTo = KeyValue From AppConfig Where Keytext =  'Notification.HireNYC.EmailTo'    
      
      
  SELECT DISTINCT RM.RequirementID          
   ,RequirementOpenDate=isnull(rm.ModifiedDate,rm.CreatedDate),      
   RM.RequirementCode,    
   JTM.JobTitleText AS JobTitle,      
   city.CityName AS City,      
   zm.ZIPCode AS ZipCode,      
   sm.StateShortName AS StateShortName        
  ,CM.ClientName   
  --,EmailTo = @EmailTo
  from RequirementMaster RM with(nolock)          
   inner join JobTitleMaster JTM with(nolock)          
    on jtm.jobtitleId=RM.jobtitleID          
   inner join ClientMaster CM with(nolock)          
    on CM.ClientID=RM.ClientID          
   LEFT JOIN RequirementLocation RL with(nolock)          
    on RL.RequirementID=RM.RequirementID                
   LEFT JOIN AddressMaster AM with(nolock)          
    on AM.AddressID=RL.AddressID          
   LEFT JOIN ZIPCodeMaster ZM with(nolock)          
    on ZM.ZIPCodeID=AM.ZIPCodeID          
   LEFT JOIN CityMaster City  with(nolock)          
    on City.CityID=zm.CityID          
   LEFT JOIN StateMaster SM with(nolock)          
    on SM.StateID=City.StateID          
   LEFT  JOIN RequirementUserTxn rutxn WITH (NOLOCK) ON rutxn.RequirementID = RM.RequirementID          
   --LEFT JOIN UserMaster SDMUser WITH(NOLOCK) ON rutxn.SDMID=SDMUser.UserID              
   INNER JOIN @tblType tb on tb.RequirementID=RM.RequirementID          
                
 END TRY          
          
 BEGIN CATCH          
  EXEC dbo.Usperrorhandling          
 END CATCH;          
END

GO

