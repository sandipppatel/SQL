CREATE PROCEDURE [dbo].[Beta_usp_Get_Candidate_ResumeTab]                               
--===============================================                              
 --Author  : Haresh Kyada                              
 --Created ON. : 21/11/2017                              
 --Description : Candidate Resume for individual candidate                              
 --Parameter : exec [Beta_usp_Get_Candidate_ResumeTab] 1,1320139 ,0                                
--===============================================                              
/*                              
Change History ----------------------------------------------------------------------------                              
SrNo.   Changed by   Changed Date       Desc.                              
1       Sunil Jadhav  05-Sep-2023        Get only top 20 Skills Based on Skill detail Priority Level --Req From AI team                               
2       Kruti tur   30-Nov-2023        Added WaySkillUsed for candidate detail & submission check list page - 10013                            
3       Srishti Gaur  18-June-2024       Add a column IsMergeCandidate to check if duplicates are available - 10404                              
4       Brijesh Dixit  17-Jan-2025     CAB 11220                    
5       Brijesh Dixit  3-Jan-2025         CAB 11220 - enhancement                    
6       Brijesh    12/03/2025         CAB 11432                   
7      Vishakha Thorave 7-July-2025        Added the Column's to add the toolip for talentshowcase           
8     Abhishek Thakur 8 - AUgust - 2025  Added the preferred Communication of the candidate    
9		Ravisha		17-Oct-2025				Changed the alias for CandidateRangamworksTxn to ctr
*/                                        
--DECLARE                              
 @CompanyID TINYINT=0                              
 ,@CandidateID INT = 0  
 ,@UserID INT=0  
AS                              
                              
BEGIN                              
  BEGIN TRY                              
    SET NOCOUNT ON                         
                   
     DECLARE @PermissionID INT;          
          
 SELECT @PermissionID = PermissionID          
 FROM UserPermission WITH (NOLOCK)          
 WHERE UserID = @UserID          
   AND PermissionID = (          
   SELECT KeyValue          
   FROM AppConfig WITH (NOLOCK)          
   WHERE KeyText = 'RangamWorks-Groups'          
   );          
        SET @PermissionID = ISNULL(@PermissionID, 0);    
  
  
  
 Declare @CandidateSourceMasterID int = 0 ,@CandidateSourceTxnID int =0 ,@LoginTypeID int =0,                    
 @ClientID int = 0, @OtherCandidateSource varchar(100) = null,@AssignedJobCoach  int = 0,@SupportProviderID int = 0;        
                 
  DECLARE @TalentshowCaseReason VARCHAR(MAX),                 
        @ResonTypeID INT,                 
        @UserNameofRecruiter VARCHAR(100);                
                
  SELECT TOP 1                 
   @UserNameofRecruiter = u.DisplayUserName,                  
   @TalentshowCaseReason = (                  
    SELECT STRING_AGG(rm.Reason, ', ')                    
    FROM STRING_SPLIT(Tsc.TalentShowCaseReasonIDS, ',') AS split                    
    INNER JOIN TalentShowCaseReasonMaster rm                     
    ON TRY_CAST(split.value AS INT) = rm.TalentShowCaseReasonMasterID                    
   ),                  
   @ResonTypeID = (                  
    SELECT TOP 1 rt.ReasonTypeID                     
    FROM STRING_SPLIT(Tsc.TalentShowCaseReasonIDS, ',') AS split                    
    INNER JOIN TalentShowCaseReasonMaster rm                     
    ON TRY_CAST(split.value AS INT) = rm.TalentShowCaseReasonMasterID                    
    INNER JOIN ReasonTypeMaster rt                    
    ON rm.ReasonTypeID = rt.ReasonTypeID                    
   )                  
  FROM                     
   CandidateTalentShowCaseHistory Tsc                     
  INNER JOIN                     
   UserMaster U ON U.Userid = Tsc.CreatedBy                    
  WHERE                     
   Tsc.CandidateID = @CandidateID                   
  ORDER BY                 
   Tsc.CreatedDate DESC;                   
                
                      
  SELECT                    
 @CandidateSourceMasterID=Cm.CandidateSourceMasterID,                      
 @CandidateSourceTxnID =Cm.CandidateSourceTxnID,                      
 @LoginTypeID = LM.LoginTypeID,                    
 @AssignedJobCoach = CM.AssignedJobCoach,                    
 @OtherCandidateSource = CM.OtherCandidateSource,                    
 @ClientID = Cm.ClientID,               
 @SupportProviderID = SPCC.SupportProviderID           
          
  FROM CandidateMaster CM                       
  Left Join CandidateLoginTypeTxn LM  WITH(NOLOCK)                        
  On CM.CandidateID =LM.CandidateID  and LM.IsActive = 1              
  Left Join SupportProviderCandidateConnection SPCC  WITH(NOLOCK)                       
  On CM.CandidateID =SPCC.CandidateID and SPCC.IsActive = 1               
          
  WHERE CM.CandidateID=@CandidateID                       
                               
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
 ,CPE.GapPeriod as GapPeriod               ,CPE.Achievements as Achivements                              
 ,CPE.Certification as Certificates                              
 ,CPE.LinkedInProfileUrl as LinkedInWebsite                     
 ,CPS.ResumeSummary as ResumeSummary                              
  ,CPS.ExecutiveSummary as ExecutiveSummary                              
  ,CPS.ManagementSummary as ManagementSummary                              
  ,CPE.CandidateProfessionalExperienceDetailsID                              
  ,CPS.CandidateProfessionalSummaryDetailsID                       
   ,@CandidateSourceMasterID as CandidateSourceMasterID                      
   ,@CandidateSourceTxnID as CandidateSourceTxnID                      
 ,@LoginTypeID as LoginTypeID                    
   ,@SupportProviderID as SupportProviderID                    
   ,@AssignedJobCoach as JobCoach                  
   ,@ClientID as EmployerClientID                    
 ,@OtherCandidateSource as OtherCandidateSource                   
  ,@TalentshowCaseReason TalentshowCaseReason                 
  ,@ResonTypeID ReasonTypeID                
  ,@UserNameofRecruiter UserNameofRecruiter               
  ,IsEmail = ISNULL(CPC.IsEmail, 0)        
   ,IsSms   = ISNULL(CPC.IsSMS, 0)        
   ,IsPhone = ISNULL(CPC.IsPhone, 0)        
   ,IsOther = ISNULL(CPC.IsOther, 0)       
 ,CASE       
  WHEN EXISTS (SELECT 1 FROM Candidateflag f WHERE f.flagid = 27 AND f.CandidateID = CD.CandidateID)       
  THEN 1      
  ELSE 0      
 END AS IsTalentShowcase      ,IsMergeCandidate =                         
  (CASE WHEN EXISTS (SELECT 1 FROM CandidateMergeTxn CMT WITH(NOLOCK) WHERE CD.CandidateID =  CMT.CandidateID or CD.CandidateID = CMT.MergedCandidateID)                        
   THEN 0 ELSE                         
   CASE WHEN EXISTS (Select 1 from [CandidateDuplicateProfile] CDP WITH(NOLOCK) WHERE CDP.CandidateID =  CD.CandidateID                        
   ) THEN 1 ELSE 0 END                        
   END)                      
--   ,IsSSNDescrepency = CASE WHEN                          
--  EXISTS (                    
--    SELECT 1                     
--    FROM CandidateSSNDiscrepancy CSD WITH (NOLOCK)                     
--    WHERE CSD.CandidateID = @CandidateID                     
--      AND CSD.[Status] = 'Pending'                     
--      AND CSD.DiscrepancyID = (                    
--          SELECT MAX(DiscrepancyID)                     
--          FROM CandidateSSNDiscrepancy                     
--          WHERE CandidateID = @CandidateID                    
--      )                    
--) THEN 1 ELSE 0 END                       
  --CASE WHEN                        
  --EXISTS(Select 1 from [CandidateDuplicateProfile] CDP WITH(NOLOCK) WHERE CDP.CandidateID =  CD.CandidateID                              
  --    AND EXISTS(SELECT 1 FROM CandidateMergeTxn CMT WITH(NOLOCK) WHERE CDP.CandidateID =  CMT.CandidateID ))                              
  --    THEN 1 ELSE 0 END                            
 FROM Beta_vw_Candidate_All_Detail CD                              
    LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK)                              
    ON CF.CandidateID = CD.CandidateID                              
  LEFT JOIN Beta_vw_Candidate_Flags Flags WITH (NOLOCK)                              
   ON Flags.CandidateID=CD.CandidateID                              
  LEFT JOIN Beta_vw_HiredCandidateList hired WITH (NOLOCK)                
   ON hired.CandidateID=CD.CandidateID         
   LEFT JOIN CandidatePreferredCommunication CPC WITH (NOLOCK)            
  ON CD.CandidateID = CPC.CandidateID            
   LEFT JOIN CandidateProfessionalExperienceDetails CPE WITH (NOLOCK) ON CD.ExperiencesID=CPE.ExperiencesID                              
   LEFT JOIN CandidateProfessionalSummaryDetails CPS WITH (NOLOCK) ON CD.CandidateID=CPS.CandidateID                              
 WHERE CD.CandidateID=@CandidateID and CD.CompanyID=@CompanyID   
  AND (          
        (@PermissionID = 0 AND NOT EXISTS (          
            SELECT 1           
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)          
            WHERE cr.CandidateID = CD.CandidateID          
              AND cr.CompanyID = CD.CompanyID          
        ))          
   OR          
   (@PermissionID > 0 AND EXISTS (          
    SELECT 1           
    FROM CandidateRangamworksTxn cr WITH (NOLOCK)          
    WHERE cr.CandidateID = CD.CandidateID          
      AND cr.CompanyID = CD.CompanyID          
   ))          
   )  
                                 
 SELECT TOP 30 sd.SkillDetailID                              
   ,sd.SkillsID                              
   ,sd.SkillID                              
   ,sd.SkillLevelID                              
   ,sd.LastUsed                              
   ,sd.YearsUsed                              
   ,slm.SkillLevelName              
   ,sm.SkillName                                 
   ,cr.ResumeID                              
   ,sdws.WaySkillUsed                                         
 FROM SkillDetail sd WITH (NOLOCK)                              
  LEFT jOIN SkillDetailPriorityLevel SDPL WITH (NOLOCK) ON SDPL.SkillDetailID=SD.SkillDetailID                              
  LEFT JOIN SkillDetailWaySkillUsed sdws WITH (NOLOCK)                              
   ON sdws.SkillDetailID = sd.SkillDetailID                              
  LEFT JOIN SkillLevelMaster slm WITH (NOLOCK)                              
   ON slm.SkillLevelID=sd.SkillLevelID                               
  INNER JOIN SkillMaster sm WITH (NOLOCK)                              
   ON sm.SkillID=sd.SkillID                              
  INNER JOIN ResumeSkills rs  WITH (NOLOCK)                              
   ON RS.SkillsID=sd.SkillsID                              
  INNER JOIN CandidateResume cr WITH (NOLOCK)                              
   ON cr.ResumeID=RS.ResumeID                              
                              
 WHERE CR.CandidateID=@CandidateID AND cr.CompanyID=@CompanyID   
  AND (          
        (@PermissionID = 0 AND NOT EXISTS (          
            SELECT 1           
            FROM CandidateRangamworksTxn ctr WITH (NOLOCK)          
            WHERE ctr.CandidateID = CR.CandidateID        
              AND ctr.CompanyID =CR.CompanyID          
        ))          
   OR          
   (@PermissionID > 0 AND EXISTS (          
    SELECT 1           
    FROM CandidateRangamworksTxn ctr WITH (NOLOCK)          
    WHERE ctr.CandidateID = CR.CandidateID     
      AND ctr.CompanyID = CR.CompanyID         
   ))          
   )  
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
  AND (          
        (@PermissionID = 0 AND NOT EXISTS (          
            SELECT 1           
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)          
            WHERE cr.CandidateID = SR.CandidateID        
              AND cr.CompanyID = SR.CompanyID          
        ))          
   OR          
   (@PermissionID > 0 AND EXISTS (          
    SELECT 1           
    FROM CandidateRangamworksTxn cr WITH (NOLOCK)          
    WHERE cr.CandidateID = SR.CandidateID     
      AND cr.CompanyID = SR.CompanyID          
   ))          
   )  
  ORDER by SR.CreatedDate DESC                    
                              
  EXEC Beta_usp_GetAll_Candidate_PastEmployment @CompanyID=@CompanyID,@CandidateID=@CandidateID                              
                               
  END TRY                              
  BEGIN CATCH                              
    EXEC uspErrorHandling                              
  END CATCH;                              
END

GO

