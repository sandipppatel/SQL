


 

CREATE VIEW [dbo].[vw_JobCollectionWithLocationValueIndexed]        
WITH SCHEMABINDING        
---- =============================================        
-- Author:      Hares Hkyada        
-- Date:        2025-09-18        
-- Description: Indexed view to join JobCollection with ZipCode, City, and State info.        
-- =============================================        
AS        
SELECT jc.JobCollectionID,        
        jc.ZipCode,  
        JC.CityName,  
        JC.StateName,  
        JC.StateShortName,  
        JC.JobTitle,         
        JC.Location,    
        JC.CreatedDate,      
        JC.JobCollectionSourceID,   
        JC.StateName + ' ('+ JC.StateShortName+')' as State1,              
        JC.CityName + ', ' + JC.StateShortName  AS City1,  
        JC.CityName + ', ' + JC.StateShortName + ' ' + JC.ZIPCode AS Zipcode1
FROM dbo.JobCollection jc    
WHERE jc.JVID IS NOT NULL        
  AND jc.Location IS NOT NULL          
  AND jc.IsActive = 1            
  AND jc.JobStatus = 1    
  AND JC.JobCollectionSourceID IN (2);

GO

