

CREATE VIEW [dbo].[vw_RW_ValidCandidates]
AS
	SELECT CM.CandidateID
		, CM.FirstName
		, CM.LastName
		, CM.Email
		, CM.CreatedDate
		, CM.ProfileUpdateDateByCandidate
		, CM.TenantMasterID
		--, TM.SiteName
		, [SiteName] = VW.StateName
		, [Portal] = TM.SiteName
		, CM.LinkID
	FROM CandidateMaster CM
	LEFT JOIN TenantMaster TM ON CM.TenantMasterID = TM.TenantMasterID
	INNER JOIN vw_CandidateBasicDetail VW ON CM.CandidateID = VW.CandidateID
	WHERE NOT EXISTS (
		SELECT 1
		FROM CandidateFlag CF
		WHERE CF.CandidateID = CM.CandidateID AND FlagID IN (4,8,14,29,30)
	)

GO

