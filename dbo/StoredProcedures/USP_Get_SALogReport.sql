CREATE PROCEDURE [dbo].[USP_Get_SALogReport]
/*
Author		: Shailesh Desai
Created On	: 16/11/2016
Description	: For SALog Report
Parameters	:
			EXEC  [dbo].[USP_Get_SALogReport] 1,20,17699,1
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@RequirementID int =null
	,@FilterId int = null
AS
BEGIN

		

		BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize

			Select  CM.CandidateID,
						ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL)AS CandidateName
						,CM.Home
						,CM.Mobile
						,CM.Fax
						,CM.Work
						,CM.WorkExt
						,isnull(PM.PriorityText,'--')as PriorityText
						,COUNT(1) OVER () TotalCount
						FROM Selection S WITH (NOLOCK)
						INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = S.SelectionID
						--INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID
						INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
						LEFT JOIN PriorityMaster PM WITH (NOLOCK) ON pm.PriorityID= S.PriorityID
						--Left JOIN CandidateCallConversationTxn CCT  ON CCT.CandidateID = s.CandidateID
						where S.RequirementID = @RequirementID AND S.PriorityID = 1
							AND  ((@FilterId=1 and s.CandidateID NOT IN (Select CandidateID from CandidateCallConversationTxn where RequirementID = @RequirementID))
							OR (@FilterId=2 and s.CandidateID IN (Select CandidateID from CandidateCallConversationTxn where RequirementID = @RequirementID))
							OR (@FilterId=3 and 1=1))

			order by CM.CandidateID
			Offset @firstRecord rows
			FETCH NEXT @PAGESIZE ROWS ONLY OPTION (RECOMPILE);
		SET NOCOUNT OFF;
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

