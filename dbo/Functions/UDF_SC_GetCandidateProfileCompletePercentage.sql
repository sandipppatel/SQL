-- =============================================
-- Author:		Brett Wertz
-- Create date: 2025-01-28
-- Description:	Get the completion percentage of a candidates profile.
-- PRINT dbo.UDF_SC_GetCandidateProfileCompletePercentage(19) -- Returns 0 because no candidateID = 19 exists
-- =============================================
CREATE FUNCTION [dbo].[UDF_SC_GetCandidateProfileCompletePercentage]
(
	-- Add the parameters for the function here
	@InputCandidateID INT
)
RETURNS INT
AS
BEGIN
	-- Return the result of the function
	RETURN (
		CASE WHEN NOT EXISTS (SELECT 1 FROM CandidateMaster WITH (NOLOCK) WHERE CandidateID = @InputCandidateID) THEN 0
		ELSE (
			SELECT TOP 1 PercComplete = (
					50 -- For registration 50%
					+ (CASE WHEN CR.CandidateID IS NOT NULL THEN 10 ELSE 0 END) -- For resume upload 10%
					+ (CASE WHEN (
							SELECT COUNT(SM1.SkillID) AS SkillCount
							FROM SkillMaster SM1 WITH (NOLOCK)
							CROSS APPLY (SELECT SkillID, SkillsID FROM SkillDetail WITH (NOLOCK) WHERE SkillID = SM1.SkillID) SD1
							CROSS APPLY (SELECT SkillsID, ResumeID FROM ResumeSkills WITH (NOLOCK) WHERE SkillsID = SD1.SkillsID) RS1
							CROSS APPLY (SELECT ResumeID, CandidateID FROM CandidateResume WITH (NOLOCK) WHERE ResumeID = RS1.ResumeID) CR1
							GROUP BY CR1.CandidateID
							HAVING CR1.CandidateID = CM.CandidateID) >= 3 THEN 25 ELSE 0 END) -- For more than 3 Skills 25%
					+ (CASE WHEN TXN.CandidateVoluntaryDisclosureTxnID IS NOT NULL THEN 15 ELSE 0 END) -- For Voluntary Disclosure 15%
				)
			FROM CandidateMaster CM WITH (NOLOCK)
			LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CM.CandidateID = CR.CandidateID
			LEFT JOIN CandidateVoluntaryDisclosureTxn TXN ON CM.CandidateID = TXN.CandidateID
			WHERE CM.CandidateID = @InputCandidateID
		) END
	)

END

GO

