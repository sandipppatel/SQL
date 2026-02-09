
CREATE PROCEDURE [Usp_Get_Candidate_HeaderInfo]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 21-02-2017
	-- Description	: Get All Record of HEADER INFO
	-- =============================================
	@CandidateID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		 SELECT CandidateName,CBD.Email,CBD.Relocation,CBD.Mobile,CBD.Home,CBD.work,City,[State] 
			 ,PNM.PortalNameText,CR.CreatedDate,ED.TotalYears,cs.MinSalary,cs.MaxSalary,CS.PayRateTypeID
			 ,Unsubscribe=CFU.FlagID  
			 ,DNC=CFdnc.FlagID 
			 ,ProfileStatus=case when CWM.ProfileStatusID=1 then 
				'On Hold'
				ELSE
					'Active'
				END
			 FROM vw_CandidateBasicDetail CBD
			 LEFT JOIN CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID=CBD.CandidateID
			 LEFT JOIN PortalNameMaster PNM WITH(NOLOCK) ON  PNM.PortalNameID=CP.PortalNameID
			 LEFT JOIN CandidateResume CR WITH(NOLOCK) ON  CR.CandidateID=CBD.CandidateID
			 LEFT JOIN ResumeExperiences RS WITH(NOLOCK) ON  rs.ResumeID=cr.ResumeID
			 LEFT JOIN ExperienceDetail ED WITH(NOLOCK) ON  ed.ExperiencesID=RS.ExperiencesID
			 LEFT JOIN CandidateSalary CS WITH(NOLOCK) ON  cs.CandidateID=cbd.CandidateID
			 LEFT JOIN CandidateFlag CFU WITH(NOLOCK) ON cfu.CandidateID=cbd.CandidateID and cfu.FlagID=11
			 LEFT JOIN CandidateFlag CFdnc WITH(NOLOCK) ON CFdnc.CandidateID=cbd.CandidateID and cfu.FlagID=14
			 LEFT JOIN VeteranUserMaster  VUM WITH(NOLOCK) ON vum.VeteranUniqueID=cp.PortalResumeID
			 LEFT JOIN CaseWorkerMessages  CWM WITH(NOLOCK) ON CWM.UserID=vum.UserID
			 WHERE CBD.candidateID=@CandidateID
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

