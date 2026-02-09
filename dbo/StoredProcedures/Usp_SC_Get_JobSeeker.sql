
CREATE PROCEDURE [Usp_SC_Get_JobSeeker] 
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	2017-12-05
-- Description:	Check for candidate/jobseeker for sourceabled with email and password - Login
-- EXEC Usp_SC_Get_JobSeeker 12350 10897 10894 10534 3624 7261 7129
/*-----------------------------------------------------
History
-------	
Author			Date			Description
-----------------------------------------------------
Suchit Khunt	10-06-2022		Unused Code Removed
Suchit Khunt	13-06-2022		Client Id Added
Suchit Khunt	29-01-2022		Subscribe issue resolved
*/ 
-- =============================================
-- =============================================
@CandidateID INT = 0
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	-- select * FROM ResumeSkills
	SET NOCOUNT ON;
	BEGIN TRY
		--SELECT *
		SELECT TOP 1
			CM.CandidateID
		   ,CM.FirstName
		   ,CM.MiddleName
		   ,CM.LastName
		   ,CM.Email
		   ,CM.password AS [Password]
		   ,CM.WorkExperienceTypeId
		   ,Mobile AS ContactNum
		   ,CSS.ProfileUrl AS LinkedInProfileUrl
		   ,AM.Address1 AS Address
		   ,ZM.ZipCode 
		   ,(SELECT
					STUFF((SELECT
							', ' + SM1.SkillName
						FROM SkillMaster SM1 WITH (NOLOCK)
						LEFT JOIN SkillDetail SD1 WITH (NOLOCK)
							ON SM1.SkillID = SD1.SkillID
						WHERE EXISTS (SELECT
								1
							FROM ResumeSkills WITH (NOLOCK)
							WHERE ResumeID IN (CR.ResumeID)
							AND SkillsID = SD1.SkillsID)
						FOR XML PATH (''))
					, 1, 2, ''))
			AS JobInterests
		   ,WM.IsActive
		   ,WM.WorkSpaceID
		   ,JR.JobSeekerResumeID
		   ,JS.JobSeekerWorkSpaceID
		   ,SR.FileName AS ResumeLabel
		   ,SR.FileContent AS ResumePaperContent
		   ,SR.FileType AS ResumeContentType
		   ,CR.ResumeID
		   ,CM.CandidateID
		   ,CM.ClientID
		   ,(SELECT
					COUNT(RequirementID)
				FROM RequirementMaster WITH (NOLOCK))
			AS TotalRequirementCount
		   ,(SELECT
					ISNULL(IsMapToSA, 0)
				FROM TheSpectrumCareers.dbo.WorkSpaceFlagTxn WF WITH (NOLOCK)
				WHERE WF.WorkSpaceID = WM.WorkSpaceID
				AND WM.Email = CM.Email)
			AS IsSAToTSC
		   ,CASE
				WHEN EXISTS (SELECT
							CandidateID
						FROM CandidateFlag WITH (NOLOCK)
						WHERE CandidateID = @CandidateID
						AND CandidateFlag.FlagID = 12) THEN 0
				ELSE 1
			END AS IsSubscribed
		   ,TSC.TSCProfileUrl
		    ,ISNULL(SM.CountryId,CM.CountryID) AS CountryId 
		   ,CM.CandidateSourceMasterID
		   ,CM.CandidateSourceTxnID
		   ,CM.OtherClientJobRestrictTime
		   ,CM.Salt
		FROM CandidateMaster CM WITH (NOLOCK)
		LEFT JOIN CandidateContactTxn CCT WITH (NOLOCK)
			ON CM.CandidateID = CCT.CandidateID
		LEFT JOIN CandidateResume CR WITH (NOLOCK)
			ON CR.CandidateID = CM.CandidateID
		LEFT JOIN SubmissionResume SR WITH (NOLOCK)
			ON SR.CandidateID = CM.CandidateID
		LEFT JOIN CandidateSocialSite CSS WITH (NOLOCK)
			ON CSS.CandidateId = CM.CandidateID
		LEFT JOIN ResumeSkills RS WITH (NOLOCK)
			ON RS.ResumeID = CR.ResumeID
		LEFT JOIN AddressMaster AM WITH (NOLOCK)
			ON CCT.AddressID = (SELECT
						MAX(a2.AddressID)
					FROM AddressMaster a2 WITH (NOLOCK)
					WHERE AM.AddressID = a2.AddressID
					AND a2.AddressID = CCT.AddressID)
		LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK)
			ON ZM.ZIPCodeID = (SELECT
						MAX(a2.ZIPCodeID)
					FROM AddressMaster a2 WITH (NOLOCK)
					WHERE AM.ZIPCodeID = a2.ZIPCodeID
					AND a2.AddressID = CCT.AddressID)
		 
		LEFT JOIN TheSpectrumCareers.dbo.WorkSpaceMaster WM WITH (NOLOCK)
			ON WM.Email = CM.Email
		LEFT JOIN TheSpectrumCareers.dbo.JobSeekerWorkSpace JS WITH (NOLOCK)
			ON JS.WorkSpaceID = WM.WorkSpaceID
		LEFT JOIN TheSpectrumCareers.dbo.JobSeekerResume JR WITH (NOLOCK)
			ON JR.JobSeekerWorkSpaceID = JS.JobSeekerWorkSpaceID
		LEFT JOIN TSCProfile TSC WITH (NOLOCK)
			ON TSC.CandidateID = CM.CandidateID

		LEFT JOIN CityMaster CMM WITH (NOLOCK)
			ON ZM.CityID = CMM.CityID
		LEFT JOIN StateMaster SM WITH (NOLOCK)
			ON CMM.StateID = SM.StateID

		WHERE CM.CandidateID = @CandidateID
		ORDER BY SR.ResumeID DESC; 

		EXEC [dbo].[Usp_Web_Get_CandidateWorkExperience] @CandidateID;

	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END;

GO

