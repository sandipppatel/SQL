CREATE PROCEDURE [Beta_usp_Requirement_Identical_ExactMatch] 
/*
	Author		:	Haresh Kyada
	Created date:	02/02/2018
	Description	:	Procedure is useful for Requirement, viceversa
	Parameters	:	Exec [[usp_Requirement_Identical_ExactMatch]] 26001,1
	Exec [Usp_RequirementIdentical] 44856, 1, 1
	
		  
*/
@RequirementID INT = null
,@AccountType INT=1 
,@CompanyID TINYINT=0
,@PageNo INT = 1
,@PageSize INT = 20
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT RM.RequirementID
			,RM.RequirementCode
			,SMS.StatusName
			,JTM.JobTitleText
						
			,(SELECT COUNT(0)
				FROM Selection S WITH(NOLOCK)
					INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
				WHERE SS.ActionID = 1
					AND S.RequirementID = RM.RequirementID					
					AND NOT EXISTS(SELECT 1 FROM Selection WHERE RequirementID=@RequirementID and CandidateID=S.CandidateID)
					AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList WHERE CandidateID=S.CandidateID )
					AND NOT EXISTS(SELECT 1 FROM Beta_vw_FlagCandidateList WHERE CandidateID=S.CandidateID )
					-- Added By Shailesh Desai For Remove NotHirable Candidate for Client ON 05 MAY 2019
					AND NOT EXISTS(SELECT DISTINCT c.CandidateID FROM CandidateNotRehireable c WITH (NOLOCK)
						INNER JOIN CandidateNotRehireableTxn CNR WITH (NOLOCK)	
							ON c.CandidateNotRehireableID = CNR.CandidateNotRehireableID
						INNER JOIN RequirementMaster  RM WITH (NOLOCK)
							ON RM.ClientID = CNR.ClientID  AND c.CandidateID=s.CandidateID
						WHERE RM.RequirementID = @RequirementID)
				) AS Screening
			
			,(SELECT COUNT(0)
				FROM Selection S WITH(NOLOCK)
				INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
				WHERE S.RequirementID = RM.RequirementID
					AND SS.ActionID > 1
					AND SS.ActionID NOT IN (9,10)
					AND NOT EXISTS(SELECT 1 FROM Selection WHERE RequirementID=@RequirementID and CandidateID=S.CandidateID)
					AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList WHERE CandidateID=S.CandidateID )				
					AND NOT EXISTS(SELECT 1 FROM Beta_vw_FlagCandidateList WHERE CandidateID=S.CandidateID )
					-- Added By Shailesh Desai For Remove NotHirable Candidate for Client ON 05 MAY 2019
					AND NOT EXISTS(SELECT DISTINCT c.CandidateID FROM CandidateNotRehireable c WITH (NOLOCK)
						INNER JOIN CandidateNotRehireableTxn CNR WITH (NOLOCK)	
							ON c.CandidateNotRehireableID = CNR.CandidateNotRehireableID
						INNER JOIN RequirementMaster  RM WITH (NOLOCK)
							ON RM.ClientID = CNR.ClientID  AND c.CandidateID=s.CandidateID
						WHERE RM.RequirementID = @RequirementID)
				) AS AfterScreening
			
			,(SELECT COUNT(0)
				FROM Selection S WITH(NOLOCK)
					INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
				WHERE S.RequirementID = RM.RequirementID
					AND NOT EXISTS(SELECT 1 FROM Selection WHERE RequirementID=@RequirementID and CandidateID=S.CandidateID)
					AND SS.ActionID IN (9)	
				) AS Rejected	
			,COUNT(1) OVER () TotalCount		
		FROM RequirementMaster RM WITH(NOLOCK)
		INNER JOIN RequirementLocation RL WITH(NOLOCK) 
			ON RM.RequirementID = RL.RequirementID
		INNER JOIN AddressMaster AM WITH(NOLOCK) 
			ON AM.AddressID = RL.AddressID
		INNER JOIN ZIPCodeMaster ZCM WITH(NOLOCK) 
			ON ZCM.ZIPCodeID = AM.ZIPCodeID		
		INNER JOIN RequirementMaster SimRM WITH(NOLOCK) 
			ON SimRM.ClientID = RM.ClientID AND SimRM.JobTitleID = RM.JobTitleID
		INNER JOIN RequirementLocation SimRL WITH(NOLOCK) 
			ON SimRM.RequirementID = SimRL.RequirementID
		INNER JOIN AddressMaster SimAM WITH(NOLOCK) 
			ON SimAM.AddressID = SimRL.AddressID
		INNER JOIN ZIPCodeMaster SimZCM WITH(NOLOCK) 
			ON SimZCM.ZIPCodeID = SimAM.ZIPCodeID	
				AND SimZCM.ZIPCodeID = ZCM.ZIPCodeID
		INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) 
			ON RST.RequirementID = RM.RequirementID
		INNER JOIN StatusMaster SMS WITH(NOLOCK) 
			ON SMS.StatusID = RST.StatusID
		INNER JOIN JobTitleMaster JTM WITH(NOLOCK) 
			ON JTM.JobTitleID= SimRM.JobTitleID 
				AND SimRM.JobTitleID = RM.JobTitleID 
		WHERE SimRM.RequirementID = @RequirementID
			AND RM.RequirementID <> @RequirementID
			AND RM.CompanyID=@CompanyID
			AND SimRM.CompanyID=@CompanyID
		ORDER BY SimRM.RequirementID DESC Offset @firstRecord ROWS
		FETCH NEXT @pageSize rows ONLY
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

