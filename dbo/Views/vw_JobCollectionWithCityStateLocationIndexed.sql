CREATE VIEW [dbo].[vw_JobCollectionWithCityStateLocationIndexed]    
WITH SCHEMABINDING    
---- =============================================    
-- Author:      Sunil Jadhav  
-- Date:        2025-10-20    
-- Description: Indexed view to join JobCollection with ZipCode, City, and StateShortName ETC info.    
-- =============================================    
AS    
SELECT jc.JobCollectionID,    
       jc.ZipCode,     
       JC.JobTitle,     
       JC.Location ,
	   JC.CityName,
	   JC.StateName,
	   JC.StateShortName 
FROM dbo.JobCollection jc WITH (NOLOCK)       
WHERE jc.JVID IS NOT NULL    
  AND jc.Location IS NOT NULL      
  AND jc.IsActive = 1        
  AND jc.JobStatus = 1
  AND JC.JobCollectionSourceID =2;

GO

