



CREATE PROCEDURE [NOTUSED_Usp_GetAll_Candidate_Veterans] 
/*
Author		:	Haresh Kyada
Created ON.	:	17/05/2017
Description :	Veteran Candidate 
Parameter	:	exec [Usp_GetAll_Candidate_Veterans]
				
*/
@SkillID INT=0
,@StateID INT=0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
    
	IF @SkillID=0
		BEGIN
			SET @SkillID=NULL
		END
	IF @StateID=0
		BEGIN
			SET @StateID=NULL
		END

	SELECT CM.CandidateID
	,Portal=1 --1 for sourcevets and 2 comming from TSC database 
	,zm.Latitude
	,zm.Longitude	
	,zm.ZIPCode 	
	FROM [CandidateMaster] CM WITH (NOLOCK) 
		LEFT OUTER JOIN CandidatePortal CP WITH (NOLOCK) 
			ON CM.CandidateID = CP.CandidateID	
		Left JOIN candidateCONtacttxn CCT WITH (NOLOCK) 
			ON CM.CandidateID = CCT.candidateID
		Left JOIN AddressMaster AM WITH (NOLOCK) 
			ON AM.addressID = CCT.addressID
		Left JOIN Zipcodemaster ZM WITH (NOLOCK) 
			ON AM.ZipCodeID = ZM.zipcodeID
		Left JOIN CityMaster CityM WITH (NOLOCK) 
			ON CityM.CityID = ZM.CityID
		Left JOIN StateMaster SM WITH (NOLOCK) 
			ON SM.StateID = CityM.StateID	
		LEFT JOIN(
			SELECT CR.CandidateID
			FROM CandidateResume CR WITH(NOLOCK)
				INNER JOIN CandidatePortal CP WITH (NOLOCK) 
					ON CP.CandidateID = CR.CandidateID	AND CP.PortalNameID=12
				INNER JOIN  ResumeSkills RS WITH(NOLOCK)
					ON RS.ResumeID=CR.ResumeID
				WHERE RS.SkillsID IN(SELECT SD.SkillsID FROM  SkillDetail SD WITH(NOLOCK)
					WHERE SD.SkillID=ISNULL(@SkillID,SD.SkillID))				
			) SKILL ON SKILL.CandidateID=CM.CandidateID
	WHERE CP.PortalNameID = 12  
		AND zm.ZIPCodeID IS NOT NULL
		AND SM.StateID=isnull(@StateID,sm.StateID)
		AND ((@SkillID IS NULL AND 1=1) OR (SKILL.CandidateID IS NOT NULL))
		
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

