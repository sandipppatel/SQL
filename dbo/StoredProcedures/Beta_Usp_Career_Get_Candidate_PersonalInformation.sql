CREATE PROCEDURE [Beta_Usp_Career_Get_Candidate_PersonalInformation] 
/*
============================================
Author		:	Apeksha Patel
Created ON.	:	19-March-2019
Description :	Candidate Personal Information for individual candidate
Parameter	:	EXEC [Beta_Usp_Career_Get_Candidate_PersonalInformation] 1250876--1248636--1205722--1098858 --1242506--1242507--1242506----952789
=============================================
	Change History
	Sr,No       Name				 Date				Changes 
	1)			Shailesh Desai       12 SEPT 2023       Update Get Past Employment With IsActive = 1 
	2)          Sunil Jadhav         18-oct-2023        Get only top 20 Skills Based on Skill detail Priority Level --Req From AI team   
	3)			Kruti tur			 5-Dec-2023		added SkillDetailWaySkillUsed,ResumeSkills,RS.ResumeID,SKW.WaySkillUsed
=============================================
*/

@ID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT cand.CandidateID,
                    cand.FirstName,
                    cand.LastName,
                    cand.MiddleName,
                    cand.Prefix,
                    cand.SSN,
                    cand.Email,
                    ISNULL(cand.VerifiedByEmail, 0) AS VerifiedByEmail,
                    cand.Relocation,
                    cand.Home,
                    cand.Mobile,
                    cand.Work,
                    cand.WorkExt AS 'Extension',
                    cand.IsRAR,
                    CONVERT( VARCHAR, NULLIF(cand.ProfileUpdatedOn, ''), 101) AS 'ProfileUpdated',
                    CONVERT( VARCHAR, NULLIF(cand.CreatedDate, ''), 101) AS 'CandidateCreatedDate',
                    cp.PortalNameID,
                    pnm.PortalNameText,
                    cp.PortalID,
                    IsHired = CASE
                                  WHEN Hired.CandidateID > 0
                                  THEN 1
                                  ELSE 0
                              END,
                    am.AddressID,
                    ISNULL(am.Address1, '') AS 'Address1',
                    ISNULL(am.Address2, '') AS 'Address2',
                    zm.ZIPCodeID AS 'ZIPCodeID',
                    ISNULL(zm.ZIPCode, '') AS 'ZIPCode',
                    ISNULL(cm.CityName+',', '')+ISNULL(sm.StateShortName+',', '')+ISNULL(CNM.CountryShortName, '') AS 'DisplayDetailAddress',
                    dcr.DisplayCandidateResumeID,
                    dcr.HTMLResumeContent AS HTMLResumeContent,
                    CR.ResumeID AS 'ResumeID',
                    cs.IsNegotiable,
                    cs.MaxSalary,
                    cs.MinSalary,
                    cs.PayRateTypeID,
                    PRTM.PayRateTypeText,
                    cs.SalaryID,
                    RE.ExperiencesID,
                    ED.TotalYears,
                    ED.USExperience,
                    ED.Notes,
                    ED.ExperienceDetailID,
                    EJT.ExperienceJobTitleID,
                    EJT.JobTitleID,
                    JM.JobTitleText,
                    CJSP.JobSearchPriorityID,
                    JSPM.JobSearchPriorityText,
                    JobtypeTxn = STUFF(
                                      (
                                          SELECT ','+STR(CJT.JobTypeID)
                                          FROM dbo.CandidateJobtypeTxn CJT WITH (NOLOCK)
                                          WHERE CandidateID = cand.CandidateID
                                          FOR XML PATH('')
                                      ), 1, 1, ''),
                    JobtypeTxnText = STUFF(
                                          (
                                              SELECT ','+JTM.JobTypeText
                                              FROM dbo.CandidateJobtypeTxn CJT WITH (NOLOCK)
                                                   INNER JOIN JobTypeMaster JTM WITH (nolock) ON JTM.JobTypeID = CJT.JobTypeID
                                              WHERE CandidateID = cand.CandidateID
                                              FOR XML PATH('')
                                          ), 1, 1, ''),
                    cand.Relocation,
  CPI.[FileName],
                    CPI.FileContent,
                    CAVAL.AvailablityDate,
                    CAVAL.AvailableWithIn,
                    CAVAL.Comment AS [AvailableComment],
   RelocationCityorState = (ISNULL(
                                                   (
                                                       SELECT zm.ZIPCode+ISNULL(' ('+cm.CityName+',', '')+ISNULL(sm.StateShortName+',', '')+ISNULL(zm.ZIPCode+')', '')
                                                   )+'; ', '')),
             (
                 SELECT 'z-'+RTRIM(LTRIM(zm.ZIPCode))+';'
             ) AS SelectedCityorState,
                    IsJobAffectedByCOVID19 = CASE
                                                 WHEN CF1.CandidateFlagID > 0
                                                 THEN 1
                                                 ELSE 0
                                             END,
					cand.CityID,
					cand.CountryID,
					cand.CompanyID AS CandidateCompanyID,
					ARSM.SourceName As CandidateRegistrationSourceName,
					ARSM.CandidateRegistrationSourceMasterId As CandidateRegistrationSourceMasterId,
					CPLT.CandidateJobLocationID,
					CJL.CandidateJobLocationName,
					CNM.CountryName,
					CPS.DeactivateReasonID , 
					CPS.Reason as OtherReasonText,
					DRM.DeactivateReason,
					CTFA.IsActivate,
					cand.VerifiedByEmail as IsEmailVerified
             FROM CandidateMaster cand WITH (NOLOCK)
                  LEFT JOIN CandidatePortal cp WITH (nolock) ON cp.CandidateID = cand.CandidateID
                  LEFT JOIN portalNameMaster PNM WITH (nolock) ON Pnm.portalNameID = Cp.PortalNameID
                  LEFT JOIN vw_HiredCandidateList hired ON hired.CandidateID = cand.CandidateID
                  LEFT JOIN CandidateContactTxn cct WITH (NOLOCK) ON cct.CandidateID = cand.CandidateID
                  LEFT JOIN AddressMaster am WITH (NOLOCK) ON am.AddressID = cct.AddressID
                  LEFT JOIN ZIPCodeMaster zm WITH (NOLOCK) ON zm.ZIPCodeID = am.ZIPCodeID
                  LEFT JOIN CityMaster cm WITH (NOLOCK) ON cm.CityID = zm.CityID
                  LEFT JOIN StateMaster sm WITH (NOLOCK) ON sm.StateID = cm.StateID
                  LEFT JOIN CountryMaster CNM WITH (NOLOCK) ON CNM.CountryID = sm.CountryID
                  LEFT JOIN DisplayCandidateResume DCR WITH (NOLOCK) ON DCR.CandidateID = cand.CandidateID
                  LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = cand.CandidateID
                  LEFT JOIN CandidateSalary CS WITH (NOLOCK) ON CS.CandidateID = cand.CandidateID
                  LEFT JOIN ResumeExperiences RE WITH (NOLOCK) ON RE.ResumeID = CR.ResumeID
                  LEFT JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID
                  LEFT JOIN ExperienceJobTitle EJT WITH (NOLOCK) ON EJT.ExperienceDetailID = ED.ExperienceDetailID
                  LEFT JOIN JobTitleMaster JM WITH (NOLOCK) ON JM.JobTitleID = EJT.JobTitleID
                  LEFT JOIN CandidateJobSearchPriority CJSP WITH (NOLOCK) ON CJSP.CandidateID = cand.CandidateID
                  LEFT JOIN JobSearchPriorityMaster JSPM WITH (NOLOCK) ON JSPM.JobSearchPriorityID = CJSP.JobSearchPriorityID
                  LEFT JOIN PayRateTypeMaster PRTM WITH (NOLOCK) ON PRTM.PayRateTypeID = CS.PayRateTypeID
                  LEFT JOIN CandidateProfileImage CPI WITH (NOLOCK) ON CPI.CandidateID = cand.CandidateID
                  LEFT JOIN CandidateAvailability CAVAL WITH (NOLOCK) ON CAVAL.CandidateID = cand.CandidateID
                  LEFT JOIN CandidateFlag CF1 WITH (NOLOCK) ON CF1.CandidateID = cand.CandidateID
                                                               AND CF1.FlagID = 23
				  LEFT JOIN CandidateRegistrationSourceMaster ARSM WITH (NOLOCK) ON ARSM.CandidateRegistrationSourceMasterId = cand.CandidateRegistrationSourceMasterId
				  LEFT JOIN [CandidatePreferedLocationTxn] CPLT ON CPLT.CandidateID = cand.CandidateID
				  LEFT JOIN CandidateJobLocation CJL WITH (NOLOCK) ON CJL.CandidateJobLocationID = CPLT.CandidateJobLocationID
				  LEFT JOIN CandidateProfileStatusTxn CPS WITH (NOLOCK) ON CPS.CandidateID = cand.CandidateID
				  LEFT JOIN DeactivateReasonMaster DRM WITH (NOLOCK) ON DRM.DeactivateReasonID = CPS.DeactivateReasonID
				  LEFT JOIN CandidateTwoFactorAuthentication CTFA WITH (NOLOCK) ON CTFA.CandidateID = cand.CandidateID
             WHERE cand.CandidateID = @ID; --1103604--952789
             --Candidate Flags
             SELECT cf.CandidateFlagID,
                    cf.FlagID
             FROM CandidateFlag cf WITH (NOLOCK)
       WHERE cf.CandidateID = @ID;
	
             --List of Candidate Resumes
             SELECT sr.ResumeID,
                  sr.FileName,
                    sr.CreatedDate
             FROM SubmissionResume sr WITH (NOLOCK)
             WHERE sr.CandidateID = @ID;

             --List of Skills
             SELECT  SD.SkillDetailID,
                    SD.SkillsID,
                    SD.SkillID,
                    SD.SkillLevelID,
                    SD.LastUsed,
                    SD.YearsUsed,
                    SLM.SkillLevelName,
                    Sm.SkillName,
                    RS.ResumeID
					,SKW.WaySkillUsed
             FROM CandidateResume CR WITH (NOLOCK)
                  INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.ResumeID = CR.ResumeID 
                  INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillsID = RS.SkillsID
				  INNER JOIN SkillDetailPriorityLevel SDPL WITH (NOLOCK) ON SD.SkillDetailID=SDPL.SkillDetailID
                  INNER JOIN SkillMaster SM WITH (NOLOCK) ON SM.SkillID = SD.SkillID
                  INNER JOIN SkillLevelMaster SLM WITH (NOLOCK) ON SLM.SkillLevelID = SD.SkillLevelID
				  LEFT OUTER JOIN SkillDetailWaySkillUsed SKW WITH (NOLOCK) ON SKW.SkillDetailID = SD.SkillDetailID 
             WHERE CandidateID = @ID
             ORDER BY SDPL.PriorityLevel DESC	;

             --1098858
             --List of Candidate Past Employments
             SELECT CPE.CandidatePastEmploymentID,
                    CPE.EmployerName,
                    CPE.StartDate,
					CPE.EndDate,                    
                    CPE.Comments,
                    CPE.Location,
                    CPE.CandidateID,
					CPE.JobTitle
             FROM CandidatePastEmployment CPE
             WHERE CPE.CandidateID = @ID AND CPE.IsActive = 1
             ORDER BY CPE.CandidatePastEmploymentID DESC;

             --Display Candidate Resume
             --select top 1 dcr.DisplayCandidateResumeID 	
             --						,dcr.HTMLResumeContent as HTMLResumeContent
             --				from DisplayCandidateResume dcr with (nolock)
             --			where dcr.CandidateID=@ID
             --Candidate Additional Emails
             SELECT AdditionalEmailID,
                    AdditionalEmail,
                    AdditionalCandidateID = CandidateID
             FROM CandidateAdditionalEmail WITH (NOLOCK)
             WHERE CandidateID = @ID;


         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

