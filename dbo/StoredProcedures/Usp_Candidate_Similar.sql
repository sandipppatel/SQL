



CREATE PROCEDURE [Usp_Candidate_Similar] 
/*
Author		:	 Haresh 
Updated ON.	:	20/08/2015
Description :	Candidate Details
Parameter	:	exec [dbo].[Usp_Candidate_Similar]  @PageNo = 1,
					@PageSize = 1000,
					@RequirementID = 28297,
					@RequirementIdenticalID = NULL,
					@ActionFlag= 0
*/
	 @PageNo INT = 1
	,@PageSize INT = 10
	,@RequirementID INT = NULL
	,@RequirementIdenticalID int=null
	,@ActionFlag int = 0 --0-Assesment,1-AfterScreening,2-Rejected
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		IF @PageSize IS NULL
			SET @PageSize = 10

		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize 

		IF @ActionFlag = 0
		BEGIN
				SELECT CM.CandidateID
					,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName
					,CM.Email
					,CM.Mobile
					,MS.ActionTakenDate
					,AM.ActionName 
					,COUNT(CM.CandidateID) over() AS TotalCount
					,IsHotListed = CASE WHEN (FLAGS.hotlisted>= 1)
												THEN 1 ELSE 0 END
					,IsDNC = CASE WHEN (FLAGS.DNC>= 1)
										THEN 1 ELSE 0 END	
					,CM.VerifiedByEmail --------------•	For Task:   Task 1462:Highlight Invalid Emails													
				FROM Selection S  WITH(NOLOCK)
				INNER JOIN SingleSelection SS  WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
				INNER JOIN MultipleSelection MS  WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
					AND MS.ActionTaken = SS.ActionID
				INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
				INNER JOIN ActionMaster AM WITH(NOLOCK) ON AM.ActionID = SS.ActionID
				LEFT OUTER JOIN (SELECT CandidateID
								,Sum(case when cfg.Flagid=5 then 1 else 0 end) hotlisted
								,Sum(case when cfg.Flagid=14 then  1 else 0 end) DNC
								 FROM CandidateFlag cfg WITH (NOLOCK)
                                      WHERE  cfg.FlagID IN( 5,14) 
									  GROUP BY cfg.CandidateID
						) FLAGS on FLAGS.CandidateID=cm.CandidateID
				WHERE S.RequirementID = @RequirementID
					AND SS.ActionID = 1
					AND  NOT Exists(SELECT 1 FROM Selection  WITH(NOLOCK)
						WHERE RequirementID = @RequirementIdenticalID and CM.CandidateID = Selection.CandidateID )
					AND  NOT Exists ( SELECT 1	FROM EmailToCandidate EC WITH(NOLOCK)
										INNER JOIN EmailToCandidateTxn ECT  WITH(NOLOCK) ON EC.EmailToCandidateID = ECT.EmailToCandidateID
						WHERE RequirementID = @RequirementIdenticalID and CM.CandidateID = ECT.CandidateID )

					And not exists(Select 1 from vw_HiredCandidateList where CandidateID=s.CandidateID )
					AND NOT EXISTS (
						SELECT CandidateID
						FROM [vw_FlagCandidateList] a1
						WHERE a1.CandidateID = CM.CandidateID
						)
					--and  not exists(select 1 from CandidateFlag  WITH(NOLOCK) where FlagID in(4,8,12) and CM.CandidateID = CandidateFlag.candidateID  )
			Order by CM.CandidateID ---[ctePage].[recordno]	
			OFFSET @firstRecord Rows
			Fetch NExt @pageSize Rows Only Option (RECOMPILE);				
		END
		ELSE if  @ActionFlag = 1
		BEGIN
				SELECT 
					CM.CandidateID
					,isnull(CM.FirstName,'') + ' ' + isnull(CM.LastName,'') AS CandidateName
					,CM.Email
					,CM.Mobile
					,MS.ActionTakenDate
					,AM.ActionName
					,COUNT(CM.CandidateID) over() AS TotalCount
					,IsHotListed = CASE WHEN (FLAGS.hotlisted>= 1)
												THEN 1 ELSE 0 END
					,IsDNC = CASE WHEN (FLAGS.DNC>= 1)
										THEN 1 ELSE 0 END
					,CM.VerifiedByEmail --------------•	For Task:   Task 1462:Highlight Invalid Emails
				FROM Selection S   WITH(NOLOCK)
				INNER JOIN SingleSelection SS  WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
				INNER JOIN MultipleSelection MS  WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
					AND MS.ActionTaken = SS.ActionID
				INNER JOIN CandidateMaster CM  WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
				INNER JOIN ActionMaster AM  WITH(NOLOCK) ON AM.ActionID = SS.ActionID
				LEFT OUTER JOIN (SELECT CandidateID
								,Sum(case when cfg.Flagid=5 then 1 else 0 end) hotlisted
								,Sum(case when cfg.Flagid=14 then  1 else 0 end) DNC
								 FROM CandidateFlag cfg WITH (NOLOCK)
                                      WHERE  cfg.FlagID IN( 5,14) 
									  GROUP BY cfg.CandidateID
						) FLAGS on FLAGS.CandidateID=cm.CandidateID
				WHERE S.RequirementID = @RequirementID
					AND SS.ActionID NOT IN (1,9,10)
					AND  NOT Exists (SELECT 1 FROM Selection   WITH(NOLOCK)
						WHERE RequirementID = @RequirementIdenticalID and CM.CandidateID = Selection.CandidateID )
					AND  NOT Exists(SELECT 1 FROM EmailToCandidate EC  WITH(NOLOCK)
											INNER JOIN EmailToCandidateTxn ECT WITH(NOLOCK) ON ECT.EmailToCandidateID = EC.EmailToCandidateID
						WHERE RequirementID = @RequirementIdenticalID and CM.CandidateID = ECT.CandidateID)
					--and  not exists(select 1 from CandidateFlag where FlagID in(4,8,12) and CM.CandidateID = CandidateFlag.CandidateID )
					And not exists(Select 1 from vw_HiredCandidateList where CandidateID=s.CandidateID )
					AND NOT EXISTS (
						SELECT CandidateID
						FROM [vw_FlagCandidateList] a1
						WHERE a1.CandidateID = CM.CandidateID
						)
			Order by  CM.CandidateID 
			OFFSET @firstRecord Rows
			Fetch NExt @pageSize Rows Only Option (RECOMPILE);			
		END
		ELSE if  @ActionFlag = 2
		BEGIN
				SELECT 
					CM.CandidateID
					,isnull(CM.FirstName,'') + ' ' + isnull(CM.LastName,'') AS CandidateName
					,CM.Email
					,CM.Mobile
					,MS.ActionTakenDate
					,AM.ActionName
					,COUNT(CM.CandidateID) over() AS TotalCount
					,IsHotListed = CASE WHEN (FLAGS.hotlisted>= 1)
												THEN 1 ELSE 0 END
					,IsDNC = CASE WHEN (FLAGS.DNC>= 1)
										THEN 1 ELSE 0 END
					,CM.VerifiedByEmail --------------•	For Task:   Task 1462:Highlight Invalid Emails
				FROM Selection S   WITH(NOLOCK)
				INNER JOIN SingleSelection SS  WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
				INNER JOIN MultipleSelection MS  WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
					AND MS.ActionTaken = SS.ActionID
				INNER JOIN CandidateMaster CM  WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
				INNER JOIN ActionMaster AM  WITH(NOLOCK) ON AM.ActionID = SS.ActionID
				LEFT OUTER JOIN (SELECT CandidateID
								,Sum(case when cfg.Flagid=5 then 1 else 0 end) hotlisted
								,Sum(case when cfg.Flagid=14 then  1 else 0 end) DNC
								 FROM CandidateFlag cfg WITH (NOLOCK)
                                      WHERE  cfg.FlagID IN( 5,14) 
									  GROUP BY cfg.CandidateID
						) FLAGS on FLAGS.CandidateID=cm.CandidateID
				WHERE S.RequirementID = @RequirementID
					AND SS.ActionID  IN (9)
					And not exists(Select 1 from vw_HiredCandidateList where CandidateID=s.CandidateID )
					AND NOT EXISTS (
						SELECT CandidateID
						FROM [vw_FlagCandidateList] a1
						WHERE a1.CandidateID = CM.CandidateID
						)
			Order by  CM.CandidateID 
			OFFSET @firstRecord Rows
			Fetch NExt @pageSize Rows Only Option (RECOMPILE);			
		END
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

