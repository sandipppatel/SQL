
    
CREATE PROCEDURE[Usp_SC_Requirement_Header]    
 /*    
Author  : HARESH KYADA    
Updated On : 18 OCT 2024   
Description : Fetch Details of requirement...    
--*/    
 @RequirementID INT = 0     
AS    
BEGIN    
 BEGIN TRY    
  BEGIN    
   SET NOCOUNT ON    
     
   SELECT      
    RM.RequirementID    
    ,rm.RequirementCode    
    ,rm.Slots    
    ,rm.PositionsOpened        
    ,rm.ClientJobCode    
    ,rm.RequirementDuration    
    ,jtm.JobTitleText    
    ,am.MainAddress    
    ,AM.ZIPCode    
    ,client.ClientName    
   
      
    FROM RequirementMaster RM     
     left join JobTitleMaster JTM WITH(NOLOCK) ON jtm.JobTitleID=rm.JobTitleID    
     left join RequirementLocation RL WITH(NOLOCK) ON rl.RequirementID=rm.RequirementID    
     left join [dbo].[Beta_vw_AddressDetail] AM WITH(NOLOCK) ON am.AddressID=rl.AddressID    
     inner join ClientMaster client WITH(NOLOCK) ON client.ClientID=rm.ClientID   
     WHERE rm.RequirementID=@RequirementID    
    
    
       
  END    
 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO

