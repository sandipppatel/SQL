CREATE PROCEDURE [Usp_ML_Get_CandidatelistByModifyDate]
-- =============================================
-- Author		: Mohil Takkar and Sandip Patel
-- Create date	: 10-Sep-2020
-- Description	: Get All Recent Candidates based on passing data 
-- Parameters	: Exec [Usp_ML_Get_CandidatelistByModifyDate] '2020-09-15'
-- =============================================
@ModifiedDate DATETIME = NULL
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
             SELECT cm.CandidateID AS candidateid,
                    cp.PortalName AS source,
                    REVERSE(STUFF(REVERSE(CONCAT(CASE
                                                     WHEN cm.Prefix IS NULL
                                                     THEN ''
                                                     ELSE cm.Prefix+' '
                                                 END,
                                                 CASE
                                                     WHEN cm.FirstName IS NULL
                                                     THEN ''
                                                     ELSE cm.FirstName+' '
                                                 END,
                                                 CASE
                                                     WHEN cm.MiddleName IS NULL
                                                     THEN ''
                                                     ELSE cm.MiddleName+' '
                                                 END,
                                                 CASE
                                                     WHEN cm.LastName IS NULL
                                                     THEN ''
                                                     ELSE cm.LastName+' '
                                                 END)), 1, 1, '')) AS candidatename,
                    cm.Email AS email,
                    cm.VerifiedByEmail AS isemailverified,
                    cm.Mobile AS mobile,
                    cm.Birthdate AS birthdate,
                    ed.TotalYears AS totalexperience,
                    ed.USExperience AS usexperience,
                    cr.ResumeContent AS resumecontent,
                    jspm.JobSearchPriorityText AS jobsearchstatus,
                    red.DegreeName AS highestdegree,
                    red.PassingYear AS passingyear,
                    red.IsGraduate AS isgraduate,
                    vcs.CandidateSkills AS candidateskills,
                    zm.ZIPCode AS zipcode,
                    CASE
                        WHEN cm.Relocation IS NULL
                        THEN 0
                        ELSE cm.Relocation
                    END AS willRelocate,
                    CASE
                        WHEN cm.SSN IS NOT NULL
                        THEN 1
                        ELSE 0
                    END AS isssnavailable,
                    vm.VisaName AS visastatus,
                    cv.VisaExpiryDate AS visaexpirydate,
                    cm.CreatedDate AS createddate,
                    cm.ModifiedDate AS updateddate
             FROM dbo.CandidateMaster cm WITH (NOLOCK)
                  LEFT JOIN dbo.CandidateContactTxn cct WITH (NOLOCK) ON cm.CandidateID = cct.CandidateID
                  LEFT JOIN dbo.AddressMaster am WITH (NOLOCK) ON cct.AddressID = am.AddressID
                  LEFT JOIN dbo.ZIPCodeMaster zm WITH (NOLOCK) ON am.ZIPCodeID = zm.ZIPCodeID
                  LEFT JOIN dbo.CandidatePortal cp WITH (NOLOCK) ON cm.CandidateID = cp.CandidateID
                  LEFT JOIN dbo.CandidateVisa cv WITH (NOLOCK) ON cm.CandidateID = cv.CandidateID
                  LEFT JOIN dbo.VisaMaster vm WITH (NOLOCK) ON cv.VisaID = vm.VisaID
                  LEFT JOIN dbo.CandidateResume cr WITH (NOLOCK) ON cm.CandidateID = cr.CandidateID
                  LEFT JOIN dbo.ResumeExperiences re WITH (NOLOCK) ON cr.ResumeID = re.ResumeID
                  LEFT JOIN dbo.ExperienceDetail ed WITH (NOLOCK) ON re.ExperiencesID = ed.ExperiencesID
                  LEFT JOIN dbo.ExperienceJobTitle ejt WITH (NOLOCK) ON ed.ExperienceDetailID = ejt.ExperienceDetailID
                  LEFT JOIN dbo.DisplayCandidateResume dcr WITH (NOLOCK) ON cm.CandidateID = dcr.CandidateID
                  LEFT JOIN dbo.CandidateJobSearchPriority cjsp WITH (NOLOCK) ON cm.CandidateID = cjsp.CandidateID
                  LEFT JOIN dbo.JobSearchPriorityMaster jspm WITH (NOLOCK) ON cjsp.JobSearchPriorityID = jspm.JobSearchPriorityID
                  LEFT JOIN dbo.ResumeEducation red WITH (NOLOCK) ON cr.ResumeID = red.ResumeID
                  LEFT JOIN dbo.vw_CandidateSkills vcs WITH (NOLOCK) ON cm.CandidateID = vcs.CandidateID
             WHERE cm.ModifiedDate > @ModifiedDate
                             AND NOT EXISTS
                                 (
                                     SELECT 1
                                     FROM CandidateFlag CF WITH (NOLOCK)
                                     WHERE CF.FlagID IN(8, 11, 14)
                                     AND CF.CandidateID = CM.CandidateID
                                 )
                             AND NOT EXISTS
                                 (
                                     SELECT 1
                                     FROM Beta_vw_HiredCandidateList hc WITH (NOLOCK)
                                     WHERE hc.CandidateID = CM.CandidateID
                                 )
             ORDER BY cm.ModifiedDate DESC;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

