CREATE PROCEDURE[dbo].[Usp_SC_LinkedServer_GetAllJobs_Location]        
-- =============================================        
-- Author  : Haresh Kyada        
-- Create date : 07 NOV 2025       
-- Description : Get all status with count for search job page        
-- EXEC Usp_SC_LinkedServer_GetAllJobs_Location 1,'New Jersey (NJ)#Arizona (AZ)#California (CA)'
@CountryID INT = 1          
,@StateIDs VARCHAR(2000) = NULL        
 AS        
 BEGIN        
    BEGIN TRY        
  SET NOCOUNT ON;                     
      

	  SELECT Label=SM.StateName +' ('+sm.StateShortName +')',Id=SM.StateID,SM.StateName+' ('+sm.StateShortName +')' AS LabelValue            
     FROM StateMaster SM WITH (NOLOCK)          
     INNER JOIN CountryMaster CM WITH(NOLOCK)      
      ON SM.CountryID=CM.CountryID          
     WHERE CM.CountryID=@CountryID 
 --    --==========================================================            
 ----By Location            
 ----==========================================================            
 --IF (@CountryID IS NOT NULL )          
 -- BEGIN          
 --  IF @StateIDs IS NULL         
 --   BEGIN               
       
 --    SELECT Label=SM.StateName,Id=SM.StateID,SM.StateName AS LabelValue            
 --    FROM StateMaster SM WITH (NOLOCK)          
 --    INNER JOIN CountryMaster CM WITH(NOLOCK)      
 --     ON SM.CountryID=CM.CountryID          
 --    WHERE CM.CountryID=@CountryID          
 --   END          
 -- ELSE          
 --  BEGIN          
 --   SELECT Label=city.CityName+','+SM.StateShortName,Id=city.CityID ,
	--	city.CityName AS LabelValue   
 --    FROM CityMaster city WITH (NOLOCK)      
	--	INNER JOIN StateMaster SM WITH (NOLOCK)   
	--	ON city.StateID=SM.StateID  
	--	INNER JOIN CountryMaster CM WITH(NOLOCK)      
	--	ON SM.CountryID=CM.CountryID          
	--	WHERE CM.CountryID=@CountryID 
	--	AND (SM.StateName+' ('+SM.StateShortName+')') in (select data from dbo.Split(@StateIds,'#'))
             
 --   END              
 -- END    
          
   SET NOCOUNT OFF;        
  END TRY        
 BEGIN CATCH        
  EXEC uspErrorHandling;        
    END CATCH;        
END

GO

