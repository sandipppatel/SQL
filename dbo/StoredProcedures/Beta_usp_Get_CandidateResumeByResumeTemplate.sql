CREATE PROCEDURE [Beta_usp_Get_CandidateResumeByResumeTemplate]  
-- =============================================  
-- Author  : SWETA RANA  
-- Create date : 3-9-2020  
-- Description :Candidate Resume By ClientResumeTemplate for individual   
--Parameters : Exec [Beta_usp_Get_CandidateResumeByResumeTemplate] 1,23 ,1313814,11443189  
-- =============================================  
--Change History ----------------------------------------------------------------------------  
--SrNo.   Changed by    Changed Date    Desc.  
-- 1.           Sunil Jadhav            18-oct-2023                 Get only top 20 Skills Based on Skill detail Priority Level --Req From AI team   
  
-- 2.           Sweta Rana    7-Nov-2023     Added new field Availablity ,Langauage Known ,AvailablityDate in select CAB 10013  
-- =============================================  
@CompanyID   TINYINT = 1,  
@ClientID    INT     = 0,  
@CandidateID INT     = 0,  
@SelectionID INT =0  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
           IF (@CompanyID=0)  
   SELECT @CompanyID=CompanyID FROM CandidateMaster WHERE CandidateID=@CandidateID  
  
   IF (EXISTS(Select 1 from vw_HiredCandidateList Vw WITH(NOLOCK) WHERE VW.CandidateID = @CandidateID))  
   BEGIN  
     INSERT INTO HiredCandidateLog(CandidateID  
      ,Birthdate,Address1,Address2,Zipcode,DegreeName  
      ,InstitutionName,EducationDetails,PassingYear,IsGraduate,Major  
      ,Minor,EduAddress1,ZIPCodeID,VisaID,VisaNote,VisaExpiryDate  
      ,FromTab,CreatedBy,CreatedDate)  
     select CD.CandidateID, CD.HRBirthdate,CD.Address1,CD.Address2,CD.ZIPCode,CD.DegreeName,  
     CD.InstitutionName,CD.EducationDetails,CD.PassingYear,CD.IsGraduate,CD.Major,  
     CD.Minor,CD.InsAddress,CD.InsZipcodeID,CD.VisaID,CD.VisaNote,CD.VisaExpiryDate,  
     'Resume GET Tab',55,getdate()  
      FROM Beta_vw_Candidate_All_Detail CD  
          LEFT JOIN Beta_vw_Candidate_Flags Flags  
           ON Flags.CandidateID=CD.CandidateID  
          LEFT JOIN Beta_vw_HiredCandidateList hired  
           ON hired.CandidateID=CD.CandidateID  
         WHERE CD.CandidateID=@CandidateID and CD.CompanyID=@CompanyID   
   END  
  
 SELECT CD.*,Flags.Hotlisted,DNC,UnSubscribed,UnSubscribedSMS,  
 IsHired=CASE WHEN hired.CandidateID>0 THEN 1 ELSE 0 END  
 ,CandidateFlagStatus=CF.candidateID  
 ,CPE.AverageStay as AverageStay  
 ,CPE.GapPeriod as GapPeriod  
 ,CPE.Achievements as Achivements  
 ,CPE.Certification as Certificates  
 ,CPE.LinkedInProfileUrl as LinkedInWebsite  
 ,CPS.ResumeSummary as ResumeSummary  
  ,CPS.ExecutiveSummary as ExecutiveSummary  
  ,CPS.ManagementSummary as ManagementSummary  
  ,CPE.CandidateProfessionalExperienceDetailsID  
  ,CPS.CandidateProfessionalSummaryDetailsID  
  ,LanguageKnown=(Select RchilliDetailsText from CandidateRchilliDetailsTxn where CandidateID=@CandidateID and RchilliDetailsTypeID=4)  
  ,ca.AvailableWithIn as Availability  
  ,ca.AvailablityDate  
 FROM Beta_vw_Candidate_All_Detail CD  
    LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK)  
    ON CF.CandidateID = CD.CandidateID  
  LEFT JOIN Beta_vw_Candidate_Flags Flags WITH (NOLOCK)  
   ON Flags.CandidateID=CD.CandidateID  
  LEFT JOIN Beta_vw_HiredCandidateList hired WITH (NOLOCK)  
   ON hired.CandidateID=CD.CandidateID  
   LEFT JOIN CandidateProfessionalExperienceDetails CPE WITH (NOLOCK) ON CD.ExperiencesID=CPE.ExperiencesID  
   LEFT JOIN CandidateProfessionalSummaryDetails CPS WITH (NOLOCK) ON CD.CandidateID=CPS.CandidateID  
   LEFT JOIN CandidateAvailability CA WITH (NOLOCK)  
   ON CA.CandidateID=CD.CandidateID  
 WHERE CD.CandidateID=@CandidateID and CD.CompanyID=@CompanyID  
     
 SELECT TOP 30 sd.SkillDetailID  
   ,sd.SkillsID  
   ,sd.SkillID  
   ,sd.SkillLevelID  
   ,sd.LastUsed  
   ,sd.YearsUsed  
   ,slm.SkillLevelName  
   ,sm.SkillName     
   ,cr.ResumeID             
 FROM SkillDetail sd WITH (NOLOCK)  
    INNER JOIN SkillDetailPriorityLevel SDPL WITH (NOLOCK) ON SD.SkillDetailID=SDPL.SkillDetailID  
  LEFT JOIN SkillLevelMaster slm WITH (NOLOCK)  
   ON slm.SkillLevelID=sd.SkillLevelID   
  INNER JOIN SkillMaster sm WITH (NOLOCK)  
   ON sm.SkillID=sd.SkillID  
  INNER JOIN ResumeSkills rs  WITH (NOLOCK)  
   ON RS.SkillsID=sd.SkillsID  
  INNER JOIN CandidateResume cr WITH (NOLOCK)  
   ON cr.ResumeID=RS.ResumeID  
 WHERE CR.CandidateID=@CandidateID AND rs.CompanyID=@CompanyID  
 ORDER BY SDPL.PriorityLevel DESC  
   
 SELECT ResumeID  
  ,CandidateID  
  ,[FileName]  
  ,FileExtension  
  ,FileType  
  ,SR.CreatedDate  
  ,um.DisplayUserName   
 FROM SubmissionResume SR WITH (NOLOCK)  
  LEFT JOIN UserMaster UM WITH (NOLOCK)  
   ON UM.UserID=SR.CreatedBy  
  WHERE CandidateID=@CandidateID AND SR.CompanyID=@CompanyID  
  
  EXEC Beta_usp_GetAll_Candidate_PastEmployment @CompanyID=@CompanyID,@CandidateID=@CandidateID  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO

