

CREATE PROCEDURE [Beta_usp_GetAll_Candidate_Veteran_Maps] 
/*
Author		:	Haresh Kyada
Created ON.	:	01/07/2020
Description :	Veteran Candidate 
Parameter	:	exec [Beta_usp_GetAll_Candidate_Veteran_Maps]
				
*/
@SkillID INT=0
,@StateID INT=0
,@HighLatitute float=90
,@HighLongitute float=180
,@LowLatitute float=-90
,@LowLongitute float= -180 
,@CompanyID INT=0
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
    IF @HighLatitute=0 or @HighLatitute is null
		BEGIN
			SET @HighLatitute=90
		END
	IF @LowLatitute=0 or @LowLatitute is null
		BEGIN
			SET @LowLatitute=-90
		END
	IF @HighLongitute=0 or @HighLongitute is null
		BEGIN
			SET @HighLongitute=180
		END
	IF @LowLongitute=0 or @LowLongitute is null
		BEGIN
			SET @LowLatitute=-180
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
	WHERE CP.CompanyID=@CompanyID
		AND  CP.PortalNameID = 12  
		AND ZM.ZIPCodeID IS NOT NULL
		AND SM.StateID=isnull(@StateID,sm.StateID)
		AND ((@SkillID IS NULL AND 1=1) OR (SKILL.CandidateID IS NOT NULL))
		AND ZM.Longitude>=@LowLongitute and ZM.Longitude<=@HighLongitute
		AND ZM.Latitude>=@LowLatitute and ZM.Latitude<=@HighLatitute
		
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

