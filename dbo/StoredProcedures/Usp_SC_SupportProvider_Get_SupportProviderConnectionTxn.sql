
CREATE PROCEDURE[Usp_SC_SupportProvider_Get_SupportProviderConnectionTxn]   
/*-- =============================================   
-- Author:  Shilpa Kulkarni  
-- Create date: 04-sept-2024   
-- Description: Get Candidate Support Provider Connection Detail   
-- EXEC Usp_SC_SupportProvider_Get_SupportProviderConnectionTxn  4572,1320059,104562
-- =============================================*/   
@SupportProviderID INT=0,   
@CandidateID INT = 0,   
@UserID INT=0   
AS   
BEGIN   
SET NOCOUNT ON;   
 BEGIN TRY   
     
  DECLARE @RoleID INT=0   
  SELECT @RoleID=RoleID FROM UserMaster WITH(NOLOCK)    
  WHERE UserID=@UserID   
     
  DECLARE @CandidateAssignTxnID INT=0   
   
  DECLARE @IsMissingInfo BIT=0   
  SELECT @IsMissingInfo=CASE WHEN cand.Email IS NULL THEN 0   
    WHEN Cand.FirstName IS NULL THEN 0    
    WHEN cand.LastName IS NULL THEN 0   
    WHEN Cand.Mobile IS NULL THEN 0   
    WHEN cand.Over18Age IS NULL THEN 0    
    ELSE 1 END   
   FROM CandidateMaster cand WITH(NOLOCK) WHERE CandidateID=@CandidateID   
     
  IF(@IsMissingInfo=1)   
   BEGIN   
    DECLARE @cnt INT=0   
       
    SELECT @cnt=COUNT(0)    
    FROM CandidatePreferredCommunication WITH(NOLOCK)   
    WHERE CandidateID=@CandidateID   
       
    SET @IsMissingInfo=CASE WHEN @cnt>0 THEN 1 ELSE 0 END   
       
    IF(@IsMissingInfo=1)   
     BEGIN   
      SELECT @Cnt=Count(0)    
      FROM SkillDetail SD WITH(NOLOCK)   
       INNER JOIN ResumeSkills RS WITH(NOLOCK)   
        ON RS.SkillsID=SD.SkillsID   
       INNER JOIN CandidateResume CR WITH(NOLOCK)   
        ON CR.ResumeID=RS.ResumeID   
       WHERE CR.CandidateID=@CandidateID   
          
       SET @IsMissingInfo=CASE WHEN @cnt>=3 THEN 1 ELSE 0 END   
          
       IF(@IsMissingInfo=1)   
        BEGIN   
         SELECT @Cnt=Count(0)    
         FROM CandidateEducationtxn CE WITH(NOLOCK)            
         WHERE CE.CandidateID=@CandidateID   
         SET @IsMissingInfo=CASE WHEN @cnt>0 THEN 1 ELSE 0 END   
        END   
     END   
   END   
  SELECT    
   1 as HasProvider   
   ,CCM.IsActive   
   ,CCM.StatusID   
   ,CCM.IsProviderEditMyProfile   
   ,CCM.SupportProviderID      
   ,SPm.SupportProviderName   
   ,CCM.CandidateID   
  , IsAccess=CASE WHEN @RoleID=14 THEN   1   ---admin role for support provider  
WHEN CAT.UserID IS NOT NULL THEN 1 ELSE 0 END   
   ,Cand.ProfileUpdatedOn   
   ,CandidateName=ISNULL(Cand.FirstName,'')+' '+ISNULL(Cand.LastName,'')   
   ,CandidateEmail=Cand.Email   
   ,TalentChannelID=3   
 --  ,IsMissingInfo=@IsMissingInfo   
  FROM SupportProviderCandidateConnection CCM WITH (NOLOCK)   
  INNER JOIN CandidateMaster Cand WITH(NOLOCK)   
   ON Cand.CandidateID=CCM.CandidateID   
  LEFT JOIN SupportProviderCandidateAssignTxn CAT WITH(NOLOCK)   
   ON CAT.CandidateID=CCM.CandidateID   
        INNER JOIN  SupportProviderMaster spm on spm.SupportProviderID = CAT.SupportProviderID  
            AND CAT.UserID=@UserID AND CAT.SupportProviderID=@SupportProviderID  
    AND IsCandidateAssignActive=1   
  WHERE CCM.CandidateID = @CandidateId AND StatusID IN (2,5)   
  AND spm.SupportProviderID=@SupportProviderID      
  ORDER BY CCM.IsActive DESC
     --4572,104562, 1320059
     
   
 END TRY   
 BEGIN CATCH        
     EXEC uspErrorHandling;   
 END CATCH;   
SET NOCOUNT OFF;   
END

GO

