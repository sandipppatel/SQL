
CREATE PROCEDURE [USP_SC_Get_EmployerJobScanCount]
-- =============================================
-- Author		: Sunil Patel
-- Create date	: 16/02/2022
-- Description	: Retrive total and remaining job scan for employer
-- EXEC USP_SC_Get_EmployerJobScanCount 3462

-- Revised History:
--  Name : Sunil Patel
--	Date : 05/03/2022
--	DESC : To fetch correct count

-- =============================================
@ClientID INT=0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	
	SELECT 	
		isnull(sum(SPT.MaxUniqueJob + SEH.CarryForwardUniqueJob),0) AS TotalJob
		,isnull(sum(SPT.MaxUniqueJob + SEH.CarryForwardUniqueJob - SEH.UsedUniquejob),0) AS RemainingJob
		,(
				SELECT TOP 1 CONVERT(varchar,JSC.ScoreDate,107) +' '+convert(varchar,convert(time,JSC.ScoreDate),100) 
		FROM JobCollectionScore JSC 
		INNER JOIN JOBCOLLECTION JC ON JSC.JobCollectionID = JC.JobCollectionID
		INNER JOIN ClientMaptoScrapingCompany CMC WITH(NOLOCK)
			ON CMC.JobScrapingCompanyID=JC.JobScrapingCompanyID
		WHERE CMC.ClientID=@ClientID
		order by JSC.ScoreDate desc
		) as LastScoreDate

	FROM SubscriptionPlanTxn SPT WITH(NOLOCK)
	LEFT JOIN SubscriptionEmployerTxn SETxn WITH(NOLOCK)
		ON SPT.SubscriptionPlanID=SETxn.SubscriptionPlanID		
	LEFT JOIN SubscriptionEmployerTxnHistory SEH WITH(NOLOCK)
		ON SEH.SubscriptionEmployerTxnID=SETxn.SubscriptionEmployerTxnID
	WHERE 
		SETxn.EmployerID = @ClientID
		AND CAST(GETUTCDATE() as date) BETWEEN CAST(SEH.StartDate as date) AND CAST(SEH.EndDate as date)
		AND SEH.SubscriptionStatusID IN (1,3)
		--GROUP BY SETxn.CreatedDate 


	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

