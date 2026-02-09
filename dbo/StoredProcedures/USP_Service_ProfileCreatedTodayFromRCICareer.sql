

CREATE PROCEDURE [USP_Service_ProfileCreatedTodayFromRCICareer]
	-- ============================================================ -- 
	--	CREATED BY		:	SANDIP PATEL
	--	Description		:	Fetch the daily registered candidate from career site.
	--	Parameters		:   Exec USP_Service_ProfileCreatedTodayFromRCICareer 
	-- ============================================================ -- 
AS
BEGIN
	SET NOCOUNT ON;

	SELECT  CM.CandidateID
			,ISNULL(nullif(CONCAT (CM.FirstName,' ',NULLIF(CONCAT (CM.LastName,' '), ' ')), ''), CM.Email) AS CandidateName
			--,CM.CandidateID
			,ISNULL(RM.RequirementCode,'--') AS RequirementCode
			,ISNULL(RM.RequirementID,0) AS RequirementID
			,Email
			,ISNULL(Mobile,'--') AS Mobile
			,CM.CreatedDate
			,CandidateSkills= ISNULL(STUFF((
						SELECT ', ' + LTRIM(RTRIM(Convert(varchar(500),sm.SkillName)))
						FROM SkillMaster SM WITH (NOLOCK)
						INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillID = SM.SkillID
						INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID
						INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID = RS.ResumeID
						WHERE CR.CandidateID = Cm.CandidateID
						FOR XML Path('')
						), 1, 1, ''),'--')
			,CTM.CityName +', '+ STM.StateShortName +' '+ ZCM.ZIPCode AS Location
			,COUNT(0) OVER() AS TotalCount		
			,CASE
                    WHEN
         (
             SELECT TOP 1 RC.RCICandidateID
             FROM RCICandidate RC WITH (NOLOCK)
                  INNER JOIN RCICandidateTxn RCT WITH (NOLOCK) ON RC.RCICandidateID = RCT.RCICandidateID
                                                                  AND LTRIM(RTRIM(RC.Email)) = LTRIM(RTRIM(CM.Email))
         ) > 0
                    THEN 'Yes'
                    ELSE 'No'
                END CandidateWithoutRegistered
	FROM CandidateMaster CM WITH (NOLOCK)
	INNER JOIN CandidateFlag CF WITH (NOLOCK)
		ON CF.CandidateID = CM.CandidateID
	LEFT JOIN CandidateContactTxn CCT WITH (NOLOCK)
		ON CCT.CandidateID = CM.CandidateID
	LEFT JOIN AddressMaster AM WITH (NOLOCK)
		ON AM.AddressID = CCT.AddressID
	LEFT JOIN ZIPCodeMaster ZCM WITH (NOLOCK)
		ON ZCM.ZIPCodeID = AM.ZIPCodeID
	LEFT JOIN CityMaster CTM WITH (NOLOCK)
		ON CTM.CityID = ZCM.CityID
	LEFT JOIN StateMaster STM WITH (NOLOCK)
		ON STM.StateID = CTM.StateID
	LEFT JOIN Selection S WITH (NOLOCK)
		ON S.CandidateID = CM.CandidateID
	LEFT JOIN RequirementMaster RM WITH (NOLOCK)
		ON RM.RequirementID = S.RequirementID
	WHERE CF.FlagID = 12
		AND CM.CreatedDate >= DATEADD(HOUR, -24, GETDATE())

	SET NOCOUNT OFF;
END

GO

