CREATE PROCEDURE [dbo].[USP_Report_SALogReport]
/*
Author		: Shailesh Desai
Created On	: 15/11/2016
Description	: For SALog Report
Parameters	:
			EXEC  [dbo].[USP_Report_SALogReport]
*/
	@PageNo INT = 1
	,@PageSize INT = 20		
	,@ClientID INT = 0
	,@StartDate DATETIME = NULL--'2016-01-01 00:00:00.000'
	,@EndDate DATETIME = NULL--'2016-12-31 00:00:00.000'
AS
BEGIN
		
		DECLARE @firstRecord INT,@TCount INT = 0
		SET @firstRecord = (@pageNo - 1) * @pageSize

		BEGIN TRY
		SET NOCOUNT ON;


		IF OBJECT_ID('tempdb..#TRequirementIDs') IS NOT NULL
			BEGIN
				DROP TABLE #TRequirementIDs
			END

			Create Table #TRequirementIDs(
				RequirementID INT )
			Create Clustered Index IX_TRequirementIDs_RequirementID on #TRequirementIDs(RequirementId desc)
			
			
			INSERT INTO #TRequirementIDs(RequirementID)
			
			SELECT distinct S.RequirementID 
			FROM  Selection S WITH(NOLOCK) 
				INNER JOIN MultipleSelection MS WITH (NOLOCK) on s.SelectionID = ms.SelectionID
				INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
			WHERE  S.PriorityID=1 
				AND CAST( MS.ActionTakenDate AS DATE) BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
				AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)

		 	SELECT @TCount = Count(1) 
			FROM #TRequirementIDs  T INNER JOIN RequirementMaster RM WITH(NOLOCK) on T.RequirementID = RM.RequirementID 
			WHERE ( @ClientID = 0 OR RM.ClientID = @ClientID)

			SELECT 
						RM.RequirementID,
						RM.RequirementCode,
						TotalCallsSetBySA = (SELECT COUNT(MS.ActionTaken)
												FROM MultipleSelection MS WITH (NOLOCK)
												INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
												INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
												INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
												WHERE MS.ActionTaken = 1
													AND S.PriorityID = 1		 
													AND S.RequirementID = TM.RequirementID													
												),
						RemainingCalls = (SELECT COUNT(MS.ActionTaken)
												FROM MultipleSelection MS WITH (NOLOCK)
												INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
												INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
												INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
												WHERE MS.ActionTaken = 1
													AND S.PriorityID = 1		 
													AND S.RequirementID = TM.RequirementID
													AND s.CandidateID NOT IN (Select CandidateID from CandidateCallConversationTxn where RequirementID = TM.RequirementID)
												),
						CallsMadeByTRTL =(SELECT COUNT(MS.ActionTaken)
												FROM MultipleSelection MS WITH (NOLOCK)
												INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
												INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
												INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
												WHERE MS.ActionTaken = 1
												AND S.PriorityID = 1		 
												AND S.RequirementID = TM.RequirementID
												AND s.CandidateID IN (Select CandidateID from CandidateCallConversationTxn where RequirementID = TM.RequirementID)),
						
						 --(SELECT distinct Count(CandidateID)
						--						FROM CandidateCallConversationTxn WITH(NOLOCK)
						--						WHERE RequirementID = TM.RequirementID
						--						AND CandidateID IN (select CandidateID from Selection where RequirementID = TM.RequirementID and PriorityID = 1)
						--						),  
						@TCount AS TotalCount
			FROM #TRequirementIDs TM
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON tm.RequirementID = RM.RequirementID												 
			WHERE ( @ClientID = 0 OR RM.ClientID = @ClientID)
			ORDER BY  TM.RequirementID  --DESC

			Offset @firstRecord rows
			FETCH NEXT @PAGESIZE ROWS ONLY OPTION (RECOMPILE);
		SET NOCOUNT OFF;
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

