



---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [Usp_Requirement_HotList] 
/*
	Author		:	Haresh 
	Created date:	31-Aug-2014
	Description	:	Requirement Usp_Requirement_HotList...
 	Parameters	:	EXEC	 [dbo].[Usp_Requirement_HotList]
							@RequirementID  = 1
							
*/
@RequirementIDs varchar(2000)=null

AS

BEGIN
  BEGIN TRY
	 SET NOCOUNT ON
		
		select	RM.RequirementID, 
		RM.RequirementCode,
		coalesce(AM.CityName+',', '')+ coalesce(AM.StateShortName+',', '') + isnull(AM.ZIPCode, '') AS RequirementAddress,
		JT.JobTitleText,
		RD.CreatedDate,
		RD.ModifiedDate,
		RequirementOpenDate=convert(varchar(15),RM.RequirementOpenDate,101)
		,rm.RequirementDuration
		FROM RequirementMASter RM WITH (NOLOCK)
				  LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
				  LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
				  LEFT OUTER JOIN vw_AddressDetail AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
				  LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID 
				  Left Outer Join RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID      
				  Left Outer Join RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID      
			WHERE RM.RequirementID in(select item from DelimitedSplit8K(@RequirementIDs,','))
    
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

