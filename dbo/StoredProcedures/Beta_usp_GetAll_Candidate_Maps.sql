
 CREATE PROCEDURE [Beta_usp_GetAll_Candidate_Maps] 
/*
Author		:	Haresh Kyada
Created ON.	:	01/07/2020
Description :	Candidate 
Parameter	:	exec [Beta_usp_GetAll_Candidate_Maps]
			@SkillID=0
			,@StateID=0
			,@HighLatitute=40.6346
			,@HighLongitute=-74.6664
			,@LowLatitute=40.5362
			,@LowLongitute=-74.7468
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

	declare @UpdateDate datetime=DATEADD(day,-(365*2),getdate())

	SELECT CM.CandidateID
	,Portal=3 --1 for sourcevets and 2 comming from TSC database and 3 For SourcePros
	,zm.Latitude
	,zm.Longitude		
	FROM [CandidateMaster] CM WITH (NOLOCK) 
		LEFT OUTER JOIN CandidatePortal CP WITH (NOLOCK) 
			ON CM.CandidateID = CP.CandidateID	
		INNER JOIN candidateCONtacttxn CCT WITH (NOLOCK) 
			ON CM.CandidateID = CCT.candidateID
		INNER  JOIN AddressMaster AM WITH (NOLOCK) 
			ON AM.addressID = CCT.addressID
		INNER  JOIN Zipcodemaster ZM WITH (NOLOCK) 
			ON AM.ZipCodeID = ZM.zipcodeID
		INNER  JOIN CityMaster CityM WITH (NOLOCK) 
			ON CityM.CityID = ZM.CityID
		INNER  JOIN StateMaster SM WITH (NOLOCK) 
			ON SM.StateID = CityM.StateID	
		LEFT JOIN(
			SELECT CR.CandidateID
			FROM CandidateResume CR WITH(NOLOCK)
				INNER JOIN  ResumeSkills RS WITH(NOLOCK)
					ON RS.ResumeID=CR.ResumeID
				WHERE RS.SkillsID IN(SELECT SD.SkillsID FROM  SkillDetail SD WITH(NOLOCK)
					WHERE SD.SkillID=ISNULL(@SkillID,SD.SkillID))				
			) SKILL ON SKILL.CandidateID=CM.CandidateID
	WHERE CM.CompanyID=@CompanyID
		AND CM.ProfileUpdatedOn>=@UpdateDate
		AND ((@SkillID IS NULL AND 1=1) OR (SKILL.CandidateID IS NOT NULL))
		AND SM.StateID=isnull(@StateID,sm.stateID)
		AND ZM.Longitude>=@LowLongitute and ZM.Longitude<=@HighLongitute
		AND ZM.Latitude>=@LowLatitute and ZM.Latitude<=@HighLatitute
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

