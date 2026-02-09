
CREATE PROCEDURE [Beta_usp_Requirement_Open_Indexing] 
/*
	Author		:	Shailesh Desai 
	Created date:	23/12/2022
	Description	:	Open Requirement list for sending in Google Indexing API							
*/
AS

BEGIN
  BEGIN TRY
	 SET NOCOUNT ON
		
		DECLARE @LimitVal AS INT=0;
		SET @LimitVal =(select top 1 CAST( ac.Keyvalue as INT)  from appconfig ac with(nolock) where keytext='GoogleIndexingAPIBulkRunLimit') ;

		
		SELECT TOP (@LimitVal)
			RM.RequirementID, 
		RM.RequirementCode
		,JT.JobTitleText		
						,(CASE WHEN (RM.IsRemoteLocation = 1 AND RRW.IsStartRemoteDueToCovid = 1 )
						then
						(COALESCE(am.CityName+', ', '')+COALESCE(am.StateName+' ', '')) +   ' (Temporary Remote)'
						WHEN RM.IsRemoteLocation = 1 then 'US-Remote'
						ELSE
						COALESCE(am.CityName+', ', '')+COALESCE(am.StateShortName+' ', '')
						END)
						as RequirementJobDescription
		FROM RequirementMaster  rm WITH(NOLOCK)
				Inner Join RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = rm.RequirementID
				LEFT OUTER JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID			 
				LEFT OUTER JOIN Beta_vw_AddressDetail am WITH(NOLOCK) ON  rl.AddressID = am.AddressID
				LEFT OUTER JOIN RequirementRemoteWork RRW WITH(NOLOCK) ON RRW.RequirementID=RM.RequirementID	
				LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID
		WHERE RST.StatusID IN(1,11) 
		AND 
		rm.RequirementID not in (select requirementid from [IndexingAPITxn] with(nolock) where code=1)
    
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

