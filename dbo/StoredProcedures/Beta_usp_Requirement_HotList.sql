
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [Beta_usp_Requirement_HotList] 
/*
	Author		:	Haresh 
	Created date:	21/01/2018
	Description	:	Requirement Usp_Requirement_HotList...
 	Parameters	:	EXEC	 [dbo].[Usp_Requirement_HotList]
							@RequirementID  = 1
							
*/
@RequirementIDs varchar(2000)=null

AS

BEGIN
  BEGIN TRY
	 SET NOCOUNT ON
		DECLARE @tbl AS TABLE(RowID INT,TempID INT)

		INSERT INTO @tbl
		SELECT * FROM DelimitedSplit8K(@RequirementIDs, ',')
		
		DELETE FROM @tbl where TempID=0

		select	RM.RequirementID, 
		RM.RequirementCode,
		AM.MainAddress,
		JT.JobTitleText,
		RD.CreatedDate,
		RD.ModifiedDate,
		RequirementOpenDate=CONVERT(VARCHAR(15),RM.RequirementOpenDate,101)
		,rm.RequirementDuration
		FROM RequirementMASter RM WITH (NOLOCK)
			LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) 
				ON RM.RequirementID = RL.RequirementID
			LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) 
				ON RUT.RequirementID = RM.RequirementID
			LEFT OUTER JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) 
				ON RL.AddressID = AM.AddressID
			LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) 
				ON RM.JobTitleID = JT.JobTitleID 
			LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) 
				ON RD.RequirementID = RM.RequirementID      
			LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) 
				ON RR.RequirementID = RM.RequirementID      
			INNER JOIN @tbl t  
				ON t.TempID=RM.RequirementID 
    
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

