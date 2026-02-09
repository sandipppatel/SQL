
CREATE VIEW [dbo].[vw_JobCollectionWithLocationIndexed]    
WITH SCHEMABINDING    
---- =============================================    
-- Author:      Hares Hkyada    
-- Date:        2025-09-18    
-- Description: Indexed view to join JobCollection with ZipCode, City, and State info.    
-- =============================================    
AS    
SELECT jc.JobCollectionID,    
       jc.ZipCode, ZM.ZIPCodeID,    
       cm.CityID,    
       cm.StateID,    
       JC.JobTitle,     
       JC.Location,
       JC.CreatedDate,  
       JC.JobCollectionSourceID  
FROM dbo.JobCollection jc WITH (NOLOCK)     
JOIN dbo.ZipCodeMaster zm  WITH (NOLOCK) ON zm.ZipCode = jc.ZipCode    
JOIN dbo.CityMaster cm  WITH (NOLOCK) ON zm.CityID = cm.CityID    
JOIN dbo.StateMaster sm WITH (NOLOCK) ON cm.StateID = sm.StateID     
WHERE jc.JVID IS NOT NULL    
  AND jc.Location IS NOT NULL      
  AND jc.IsActive = 1        
  AND jc.JobStatus = 1
  AND JC.JobCollectionSourceID = 2;

GO

