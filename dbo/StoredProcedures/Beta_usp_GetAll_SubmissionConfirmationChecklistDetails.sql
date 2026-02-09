CREATE PROCEDURE [Beta_usp_GetAll_SubmissionConfirmationChecklistDetails] 
--	Author		: Sweta Rana
--	CreatedOn	: 10-6-2019
--	Description	: Get All Recruitment Level check list Details	
--	Parameters	: EXEC  [dbo].[Beta_usp_GetAll_SubmissionConfirmationChecklistDetails]1,46046, 1230662

-- =============================================
--Change History			
-- 1)			   Kruti tur			   30-Nov-2023				   Added WaySkillUsed for candidate detail & submission check list page - 10013																					
-- =============================================

@CompanyID TINYINT = 0
,@RequirementID INT =0
,@CandidateID INT=0

AS
BEGIN
	BEGIN TRY
				
		SET NOCOUNT ON

						--Requirement Distance in Miles
						DECLARE @MilesDistance INT=0;						
						DECLARE  @RequirementStartLatitude FLOAT
						DECLARE @RequirementStartLongitude FLOAT
						DECLARE  @CandidateStartLatitude FLOAT
						DECLARE @CandidateStartLongitude FLOAT
						DECLARE @CountryID INT

						--Latitude & Lontitude 
						SELECT @RequirementStartLatitude = Latitude,@RequirementStartLongitude = Longitude
						FROM RequirementMaster RM WITH(NOLOCK) 
						JOIN RequirementLocation RL  WITH(NOLOCK) ON RM.RequirementID=RL.RequirementID
						JOIN AddressMaster AM WITH(NOLOCK) ON RL.AddressID=AM.AddressID
						JOIN Zipcodemaster ZM WITH (NOLOCK) ON AM.ZIPCodeID=ZM.ZIPCodeID
						WHERE RM.RequirementID=@RequirementID
			
					
						SELECT @CandidateStartLatitude = Latitude,@CandidateStartLongitude = Longitude,@CountryID=CM.CountryID
						FROM CandidateMaster CM WITH(NOLOCK)
						JOIN CandidateContactTxn ctxn WITH(NOLOCK) ON CM.CandidateID=ctxn.CandidateID
						JOIN AddressMaster AM WITH(NOLOCK) ON ctxn.AddressID=AM.AddressID
						JOIN Zipcodemaster ZM WITH (NOLOCK) ON AM.ZIPCodeID=ZM.ZIPCodeID
						WHERE CM.CandidateID=@CandidateID

						SET @MilesDistance=CAST(ROUND([dbo].[UDF_FindDistanceInMiles](CAST(@RequirementStartLatitude AS REAL),CAST(@RequirementStartLongitude AS REAL)
						,CAST(@CandidateStartLatitude AS REAL),CAST(@CandidateStartLongitude AS REAL)),0) AS INT)

						

					SELECT CM.ClientName
					,JM.JobTitleText as TitleJob
					,Address1 as JobLocation 
					,@MilesDistance as JobDistance,
					PayRateToCandidate as CandidatePayRate
					,@CandidateID as CandidateID
					,CM.Category
					,RM.RequirementJobDescription
					,(SELECT ResumeID FROM CandidateResume CR WITH (NOLOCK) where CR.CandidateID=@CandidateID) as ResumeID
					From RequirementMaster RM WITH(NOLOCK)
					LEFT OUTER JOIN JobTitleMaster JM WITH(NOLOCK) on RM.JobTitleID=JM.JobTitleID 
					LEFT OUTER JOIN ClientMaster CM  WITH(NOLOCK) ON RM.ClientID=CM.ClientID
					LEFT OUTER JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID
					LEFT OUTER JOIN AddressMaster am WITH (NOLOCK) ON rl.AddressID = am.AddressID
				  --LEFT OUTER JOIN RequirementSkill rs WITH (NOLOCK) ON Rm.RequirementID=rs.RequirementID
				    LEFT OUTER JOIN RequirementSkills rs WITH (NOLOCK) ON Rm.RequirementID=rs.RequirementID and rs.ISActive = 1 and rs.FlagID = 0
					LEFT OUTER JOIN RequirementRate rate WITH (NOLOCK) ON rate.RequirementID = RM.RequirementID					
					where RM.RequirementID=@RequirementID
					AND @CompanyID=@CompanyID

					--Select MandatorySkill1,MandatorySkill2,MandatorySkill3,MandatorySkill4 from RequirementSkill WITH(NOLOCK)
					--Where RequirementID=@RequirementID
					
					SELECT  value as SkillName from RequirementSkill WITH(NOLOCK) 
					unpivot(value for Col in (MandatorySkill1, MandatorySkill2,MandatorySkill3,MandatorySkill4))as P
					WHERE P.RequirementID=@RequirementID

					SELECT TOP 30 sd.SkillDetailID
					,sd.SkillsID
					,sd.SkillID
					,sd.SkillLevelID
					,sd.LastUsed
					,sd.YearsUsed
					,slm.SkillLevelName
					,sm.SkillName   as ResumeSkillName	
					,sdwu.WaySkillUsed  --Added By Kunal
					--,cr.ResumeID											
			FROM SkillDetail sd WITH (NOLOCK)
				LEFT JOIN SkillLevelMaster slm WITH (NOLOCK)
					ON slm.SkillLevelID=sd.SkillLevelID	
				LEFT JOIN SkillDetailWaySkillUsed sdwu WITH(NOLOCK)   ---Added By Kunal
				   ON sd.SkillDetailID=sdwu.SkillDetailID
				INNER JOIN SkillMaster sm WITH (NOLOCK)
					ON sm.SkillID=sd.SkillID
				INNER JOIN ResumeSkills rs  WITH (NOLOCK)
					ON RS.SkillsID=sd.SkillsID
				INNER JOIN CandidateResume cr WITH (NOLOCK)
					ON cr.ResumeID=RS.ResumeID
			WHERE CR.CandidateID=@CandidateID AND rs.CompanyID=@CompanyID
			ORDER BY sd.SkillDetailID DESC

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

