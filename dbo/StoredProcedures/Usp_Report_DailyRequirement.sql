CREATE PROCEDURE [Usp_Report_DailyRequirement] 
/*
Author		:	Sandip Patel. 
Updated ON.	:	29/09/2015
Description :	Summery Report of Daily Requirements............
Parameter	:	Exec [Usp_Report_DailyRequirement] 
*/
	
AS       
BEGIN          
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON 
	
	 
	
			Select 
				--RAS.*, 
				RAS.RequirementID,
				RAS.Assessment,
				RAS.Prospective,
				RAS.Submission,
				RAS.Shortlisted,
				RAS.Interview,
				RAS.[Offer Received],
				RAS.[Offer Accepted],
				RAS.[Not Submitted],
				RAS.Rejected,
				RAS.Withdraw,
				RM.RequirementCode,
				CM.ClientName,
				RD.CreatedDate, 
				RD.ModifiedDate,
				(select count(0) from EmailReceiveFromSvcRequirement WITH(NOLOCK) where RequirementID=RM.RequirementID)as InBox,
				(select count(0) from EmailToCandidate WITH(NOLOCK) where RequirementID=RM.RequirementID)as OutBox
			FROM RequirementMaster RM WITH(NOLOCK)
				LEFT OUTER JOIN RequirementDates RD WITH(NOLOCK)on Rm.RequirementID=Rd.RequirementID
				LEFT OUTER JOIN ClientMaster CM WITH(NOLOCK)on CM.ClientID=RM.ClientID
				INNER JOIN vw_RequirementActionStatus RAS on RAS.[RequirementID] = RM.[RequirementID]
			WHERE CONVERT(date,RD.ModifiedDate) >=   CONVERT(date,GETDATE())
				ORDER BY RD.ModifiedDate DESC	 

	 
		
		SET NOCOUNT OFF;
		
	END TRY       
	BEGIN CATCH
		
		EXEC uspErrorHandling
	END CATCH;
END

GO

