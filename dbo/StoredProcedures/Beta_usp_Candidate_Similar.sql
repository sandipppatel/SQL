

CREATE PROCEDURE [Beta_usp_Candidate_Similar]
/*
	Author		:	Haresh Kyada
	Created date:	02/02/2018
	Description	:	Procedure is useful for Requirement find the identical requirement candidate
	Parameters	:	Exec [[usp_Candidate_Similar]] 26001,1
	Exec [beta_usp_Candidate_Similar] 1,50,1415, 1043, 1,1
*/
@PageNo INT = 1
,@PageSize INT = 10
,@RequirementID INT = NULL
,@RequirementIdenticalID INT=null
,@ActionFlag INT = 0 --1-Assesment,2-AfterScreening,3-Rejected
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		IF @PageSize IS NULL
			SET @PageSize = 10

		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize 

		IF @ActionFlag = 1
			BEGIN
				SELECT CM.CandidateID
					,ISNULL(NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName
					,CM.Email
					,CM.Mobile
					,MS.ActionTakenDate
					,AM.ActionName 
					,IsHotListed = FLAGS.hotlisted
					,IsDNC = FLAGS.DNC
					,CM.VerifiedByEmail
					,COUNT(CM.CandidateID) over() AS TotalCount
				FROM Selection S  WITH(NOLOCK)
				INNER JOIN SingleSelection SS  WITH(NOLOCK) 
					ON S.SelectionID = SS.SelectionID
				INNER JOIN MultipleSelection MS  WITH(NOLOCK) 
					ON MS.SelectionID = S.SelectionID AND MS.ActionTaken = SS.ActionID
				INNER JOIN CandidateMaster CM WITH(NOLOCK) 
					ON CM.CandidateID = S.CandidateID
				INNER JOIN ActionMaster AM WITH(NOLOCK) 
					ON AM.ActionID = SS.ActionID
				LEFT OUTER JOIN Beta_vw_Candidate_Flags FLAGS 
					ON FLAGS.CandidateID=cm.CandidateID
				WHERE S.CompanyID=@CompanyID
					AND S.RequirementID = @RequirementIdenticalID
					AND SS.ActionID = 1
					AND NOT Exists(SELECT 1 FROM Selection  WITH(NOLOCK)
						WHERE RequirementID = @RequirementID and CM.CandidateID = Selection.CandidateID )
					AND NOT Exists ( SELECT 1 FROM EmailToCandidate EC WITH(NOLOCK)
							INNER JOIN EmailToCandidateTxn ECT  WITH(NOLOCK) ON EC.EmailToCandidateID = ECT.EmailToCandidateID
						WHERE RequirementID = @RequirementID and CM.CandidateID = ECT.CandidateID )

					AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList WHERE CandidateID=s.CandidateID )
					AND NOT EXISTS (SELECT CandidateID FROM [Beta_vw_FlagCandidateList] a1 WHERE a1.CandidateID = CM.CandidateID)					
					--Exclude not rehireble
					AND NOT EXISTS(SELECT DISTINCT c.CandidateID FROM CandidateNotRehireable c WITH (NOLOCK)
						INNER JOIN CandidateNotRehireableTxn CNR WITH (NOLOCK)	
							ON c.CandidateNotRehireableID = CNR.CandidateNotRehireableID
						INNER JOIN RequirementMaster  RM WITH (NOLOCK)
							ON RM.ClientID = CNR.ClientID  AND c.CandidateID=cm.CandidateID
						WHERE RM.RequirementID = @RequirementID 			
					)
				ORDER BY CM.CandidateID 
				OFFSET @firstRecord ROWS
				FETCH NEXT @pageSize ROWS Only OPTION (RECOMPILE);
			END
		ELSE IF  @ActionFlag = 2
			BEGIN
				SELECT 
					CM.CandidateID
					,ISNULL(NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName
					,CM.Email
					,CM.Mobile
					,MS.ActionTakenDate
					,AM.ActionName
					,IsHotListed = FLAGS.hotlisted
					,IsDNC = FLAGS.DNC
					,CM.VerifiedByEmail 
					,COUNT(CM.CandidateID) over() AS TotalCount
				FROM Selection S   WITH(NOLOCK)
				INNER JOIN SingleSelection SS  WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
				INNER JOIN MultipleSelection MS  WITH(NOLOCK) ON MS.SelectionID = S.SelectionID AND MS.ActionTaken = SS.ActionID
				INNER JOIN CandidateMaster CM  WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
				INNER JOIN ActionMaster AM  WITH(NOLOCK) ON AM.ActionID = SS.ActionID
				LEFT OUTER JOIN Beta_vw_Candidate_Flags FLAGS 
					ON FLAGS.CandidateID=cm.CandidateID
				WHERE S.CompanyID=@CompanyID
					AND S.RequirementID = @RequirementIdenticalID
					AND SS.ActionID NOT IN (1,9,10)
					AND  NOT Exists (SELECT 1 FROM Selection   WITH(NOLOCK)
						WHERE RequirementID = @RequirementID AND CM.CandidateID = Selection.CandidateID )
					AND NOT Exists(SELECT 1 FROM EmailToCandidate EC  WITH(NOLOCK)
							INNER JOIN EmailToCandidateTxn ECT WITH(NOLOCK) ON ECT.EmailToCandidateID = EC.EmailToCandidateID
						WHERE RequirementID = @RequirementID and CM.CandidateID = ECT.CandidateID)
					AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList WHERE CandidateID=s.CandidateID )
					AND NOT EXISTS (SELECT CandidateID FROM [Beta_vw_FlagCandidateList] a1 WHERE a1.CandidateID = s.CandidateID)
					--Exclude not rehireble
					AND NOT EXISTS(SELECT DISTINCT c.CandidateID FROM CandidateNotRehireable c WITH (NOLOCK)
						INNER JOIN CandidateNotRehireableTxn CNR WITH (NOLOCK)	
							ON c.CandidateNotRehireableID = CNR.CandidateNotRehireableID
						INNER JOIN RequirementMaster  RM WITH (NOLOCK)
							ON RM.ClientID = CNR.ClientID AND c.CandidateID=cm.CandidateID 
						WHERE RM.RequirementID = @RequirementID 			
					)
				ORDER BY  CM.CandidateID 
				OFFSET @firstRecord ROWS
				FETCH NEXT @pageSize ROWS Only OPTION (RECOMPILE);
			END
		ELSE IF  @ActionFlag = 3
			BEGIN
				SELECT 
					CM.CandidateID
					,ISNULL(NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName
					,CM.Email
					,CM.Mobile
					,MS.ActionTakenDate
					,AM.ActionName					
					,IsHotListed = FLAGS.hotlisted
					,IsDNC = FLAGS.DNC
					,CM.VerifiedByEmail 
					,COUNT(CM.CandidateID) OVER() AS TotalCount
				FROM Selection S   WITH(NOLOCK)
				INNER JOIN SingleSelection SS  WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
				INNER JOIN MultipleSelection MS  WITH(NOLOCK) ON MS.SelectionID = S.SelectionID AND MS.ActionTaken = SS.ActionID
				INNER JOIN CandidateMaster CM  WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
				INNER JOIN ActionMaster AM  WITH(NOLOCK) ON AM.ActionID = SS.ActionID
				LEFT OUTER JOIN Beta_vw_Candidate_Flags FLAGS 
					ON FLAGS.CandidateID=cm.CandidateID
				WHERE S.CompanyID=@CompanyID
					AND S.RequirementID = @RequirementIdenticalID
					AND SS.ActionID  IN (9)
					AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList WHERE CandidateID=s.CandidateID )
					AND NOT EXISTS (SELECT CandidateID FROM [Beta_vw_FlagCandidateList] a1 WHERE a1.CandidateID = CM.CandidateID)
					--Exclude not rehireble
					AND NOT EXISTS(SELECT DISTINCT c.CandidateID FROM CandidateNotRehireable c WITH (NOLOCK)
						INNER JOIN CandidateNotRehireableTxn CNR WITH (NOLOCK)	
							ON c.CandidateNotRehireableID = CNR.CandidateNotRehireableID
						INNER JOIN RequirementMaster  RM WITH (NOLOCK)
							ON RM.ClientID = CNR.ClientID  AND c.CandidateID=cm.CandidateID
						WHERE RM.RequirementID = @RequirementID 			
					)
				ORDER BY  CM.CandidateID 
				OFFSET @firstRecord ROWS
				FETCH NEXT @pageSize ROWS Only OPTION (RECOMPILE);
			END
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

