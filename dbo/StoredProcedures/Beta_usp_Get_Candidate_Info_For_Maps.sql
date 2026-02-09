

CREATE PROCEDURE [Beta_usp_Get_Candidate_Info_For_Maps]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 18-05-2017
	-- Description	: Get Candidate Info display on Maps
	-- =============================================
@CandidateID INT = 0
,@CompanyID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		 SELECT CandidateName
			 ,CBD.Email
			 ,CBD.Relocation
			 ,CBD.Mobile
			 ,CBD.Home
			 ,CBD.work
			 ,CityName as City
			 ,StateName as  [State]
			 ,CBD.ZipCode 
			 ,PNM.PortalNameText
			 ,CR.CreatedDate
			 ,ED.TotalYears
			 ,cs.MinSalary
			 ,cs.MaxSalary
			 ,CS.PayRateTypeID
			 ,Unsubscribe=CFU.FlagID  
			 ,DNC=CFdnc.FlagID 
			 ,ProfileStatus=case when CWM.ProfileStatusID=1 then 
				'On Hold'
				ELSE
					'Active'
				END
			,Skills=STUFF((
			SELECT ', ' + sm.SkillName
				FROM SkillMaster SM WITH (NOLOCK)
					INNER JOIN SkillDetail SD WITH (NOLOCK) 
						ON SD.SkillID = SM.SkillID
					INNER JOIN ResumeSkills RS WITH (NOLOCK) 
						ON RS.SkillsID = SD.SkillsID
					INNER JOIN CandidateResume CR WITH (NOLOCK) 
						ON CR.ResumeID = RS.ResumeID
						WHERE CR.CandidateID = CBD.CandidateID
			FOR XML Path('')
			), 1, 1, '')
			,dr.HTMLResumeContent
			 FROM Beta_vw_Candidate_All_Detail CBD
			 LEFT JOIN CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID=CBD.CandidateID
			 LEFT JOIN PortalNameMaster PNM WITH(NOLOCK) ON  PNM.PortalNameID=CP.PortalNameID
			 LEFT JOIN DisplayCandidateResume DR WITH(NOLOCK) ON  dR.CandidateID=CBD.CandidateID
			 LEFT JOIN CandidateResume CR WITH(NOLOCK) ON  CR.CandidateID=CBD.CandidateID
			 LEFT JOIN ResumeExperiences RS WITH(NOLOCK) ON  rs.ResumeID=cr.ResumeID
			 LEFT JOIN ExperienceDetail ED WITH(NOLOCK) ON  ed.ExperiencesID=RS.ExperiencesID
			 LEFT JOIN CandidateSalary CS WITH(NOLOCK) ON  cs.CandidateID=cbd.CandidateID
			 LEFT JOIN CandidateFlag CFU WITH(NOLOCK) ON cfu.CandidateID=cbd.CandidateID and cfu.FlagID=11
			 LEFT JOIN CandidateFlag CFdnc WITH(NOLOCK) ON CFdnc.CandidateID=cbd.CandidateID and cfu.FlagID=14
			 LEFT JOIN VeteranUserMaster  VUM WITH(NOLOCK) ON vum.VeteranUniqueID=cp.PortalResumeID
			 LEFT JOIN CaseWorkerMessages  CWM WITH(NOLOCK) ON CWM.UserID=vum.UserID
			 WHERE CBD.candidateID=@CandidateID AND CBD.CompanyID=@CompanyID
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

