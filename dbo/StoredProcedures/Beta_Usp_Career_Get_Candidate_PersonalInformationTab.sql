
CREATE PROCEDURE [Beta_Usp_Career_Get_Candidate_PersonalInformationTab]

/*
Author		:	Shailesh Desai
Created ON.	:	17-Aug-2023
Description :	Candidate Personal Information for individual candidate
Parameter	:	EXEC [Beta_Usp_Career_Get_Candidate_PersonalInformationTab] 1248636--1205722--1098858 --1242506--1242507--1242506----952789
   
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
					CNM.CountryName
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
             WHERE cand.CandidateID = @ID; --1103604--952789
			              
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

