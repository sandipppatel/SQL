  
CREATE PROCEDURE [Beta_usp_Get_RequirementLocation]  
  
  
-- =============================================  
-- Author :Shailesh Desai  
-- Create date : 14/12/2022  
-- Description: GET location of requirement  
-- Parameters : Exec [Beta_usp_Get_RequirementLocation]  
-- =============================================  
@CompanyID TINYINT=NULL  
,@RequirementID int = 0          
   
AS  
BEGIN  
 BEGIN TRY  
 SET NOCOUNT ON;  
  SELECT CONCAT(Left(Requirementcode,Charindex('-',Requirementcode)),   
    SUBSTRING(Right(Requirementcode,LEN(Requirementcode)-LEN(Left(Requirementcode,Charindex('-',Requirementcode)))),   
    charindex('-',Right(Requirementcode,LEN(Requirementcode)-LEN(  
    Left(Requirementcode,Charindex('-',Requirementcode)))))+1, LEN(Requirementcode))) AS RequirementCode,                      
     (CASE WHEN (RM.IsRemoteLocation = 1 AND RRW.IsStartRemoteDueToCovid = 1 )  
      then  
      (COALESCE(am.CityName+', ', '')+COALESCE(am.StateName+' ', '')+ISNULL(am.ZIPCode, '')) +   ' (Temporary Remote)'  
      WHEN RM.IsRemoteLocation = 1 then 'US-Remote'  
      ELSE  
      COALESCE(am.CityName+', ', '')+COALESCE(am.StateShortName+' ', '')+ISNULL(am.ZIPCode, '')  
      END)  
      as Location,  
      (CASE WHEN (RM.IsRemoteLocation = 1 AND RRW.IsStartRemoteDueToCovid = 1 )  
      then  
      (COALESCE(am.CityName+', ', '')+COALESCE(am.StateName+' ', '')) +   ' (Temporary Remote)'  
      WHEN RM.IsRemoteLocation = 1 then 'US-Remote'  
      ELSE  
      COALESCE(am.CityName+', ', '')+COALESCE(am.StateShortName+' ', '')  
      END)  
      as LocationForJobTitle 
	  ,COALESCE(am.CityName+' ','')+COALESCE(am.StateShortName+' ', '')+ISNULL(am.CountryShortName, '') as LocationSeo  
      
    FROM RequirementMaster  rm WITH(NOLOCK)  
    LEFT OUTER JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID      
    LEFT OUTER JOIN Beta_vw_AddressDetail am WITH(NOLOCK) ON  rl.AddressID = am.AddressID  
    LEFT OUTER JOIN RequirementRemoteWork RRW WITH(NOLOCK) ON RRW.RequirementID=RM.RequirementID    
    WHERE rm.RequirementID = @RequirementID   
    AND rm.CompanyID=@CompanyID  
    
 END TRY         
    BEGIN CATCH  
    EXEC dbo.uspErrorHandling   
 END CATCH;  
END

GO

