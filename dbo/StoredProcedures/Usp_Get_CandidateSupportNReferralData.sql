CREATE PROCEDURE [Usp_Get_CandidateSupportNReferralData]  
-- =============================================  
-- Author:  Shilpa Kulkarni
-- Create date: 12 Nov 2024
-- Description: To get Candidate Client Support team details who are referred by client  
--===============================================
 @CandidateID INT = 0  
AS  
BEGIN  
 
 SET NOCOUNT ON;  

 BEGIN TRY  
 IF((SELECT count(1)  
  FROM ReferralTalent RT WITH(NOLOCK)    
  INNER JOIN CandidateMaster CM WITh(NOLOCK) ON RT.TalentEmail = CM.Email   
  INNER JOIN TenantMaster TM WITh(NOLOCK) ON TM.TenantMasterId = RT.TenantMasterId   
  INNER JOIN ClientMaster C WITh(NOLOCK) ON C.ClientID = TM.ClientID  
  WHERE CM.CandidateID = @CandidateID) > 0)  
  BEGIN  
  SELECT EmployeeFirstname  
      ,EmployeeLastname  
      ,EmployeeEmail  
      ,EmployeePhone  
      ,RT.TenantMasterId  
      ,ReferralTalentId  
      ,TalentInterest  
      ,RT.CreatedDate  
      ,C.ClientName  
      ,CM.CandidateID  
      ,Count(0) OVER() AS TotalCount  
  FROM ReferralTalent RT WITH(NOLOCK)    
  INNER JOIN CandidateMaster CM WITh(NOLOCK) ON RT.TalentEmail = CM.Email   
  INNER JOIN TenantMaster TM WITh(NOLOCK) ON TM.TenantMasterId = RT.TenantMasterId   
  INNER JOIN ClientMaster C WITh(NOLOCK) ON C.ClientID = TM.ClientID  
  WHERE CM.CandidateID = @CandidateID 
  END  
  ELSE  
  BEGIN  
  SELECT  
   CASE WHEN CHARINDEX(' ',CR.ReferredName) = 0 THEN CR.ReferredName ELSE SUBSTRING(CR.ReferredName,0,CHARINDEX(' ',CR.ReferredName)) END AS EmployeeFirstname,  
   CASE WHEN CHARINDEX(' ',CR.ReferredName) = 0 THEN CR.ReferredName ELSE SUBSTRING(CR.ReferredName,CHARINDEX(' ',CR.ReferredName),LEN(CR.ReferredName)) END AS EmployeeLastname,  
   CR.ReferredEmail AS EmployeeEmail,  
   CR.ReferredPhone AS EmployeePhone,  
   CM.TenantMasterId AS TenantMasterId,  
   0 AS ReferralTalentId,  
   NULL AS TalentInterest,  
   CM.CreatedDate AS CreatedDate,  
   C.ClientName AS ClientName,  
   CM.CandidateID AS CandidateID,  
   Count(0) OVER() AS TotalCount  
  FROM CandidateReferral CR WITH(NOLOCK)  
  INNER JOIN CandidateMaster CM WITh(NOLOCK) ON CR.CandidateID = CM.CandidateID  
  INNER JOIN ClientMaster C WITh(NOLOCK) ON C.ClientID = CR.ClientID  
  WHERE CR.CandidateID = @CandidateID  
  END  
  SELECT DISTINCT  
   C.ClientName,  
   RM.RequirementID,  
   RM.RequirementCode,  
   JT.JobTitleText,  
   CM.CandidateID,  
   RM.ClientID,  
   HABC.WorkBuddy,  
   HABC.Mentor,  
   HABC.PeerBuddy,  
   (SELECT CASE WHEN CMP.FirstName IS NOT NULL AND CMP.FirstName <> '' THEN CMP.FirstName + ' ' + ISNULL(CMP.LastName,'') ELSE SUBSTRING(CMM.Email, 0, CHARINDEX('@',CMM.Email,0)) END AS Name  
   FROM CommunityMemberMaster CMM WITH(NOLOCK)   
   LEFT JOIN CommunityMemberProfile CMP WITH(NOLOCK) ON CMP.CommunityMemberID = CMM.CommunityMemberID  
   INNER JOIN CommunityClientMemberTxn CCMT WITH(NOLOCK) ON CCMT.CommunityMemberID = CMM.CommunityMemberID  
   INNER JOIN CommunityClient CC WITH(NOLOCK) ON CC.CommunityClientID = CCMT.CommunityClientID AND CC.ClientID = C.ClientID  
   AND CMM.CommunityMemberID = HABC.WorkBuddy) AS WorkBuddyName,  
   (SELECT CASE WHEN CMP.FirstName IS NOT NULL AND CMP.FirstName <> '' THEN CMP.FirstName + ' ' + ISNULL(CMP.LastName,'') ELSE SUBSTRING(CMM.Email, 0, CHARINDEX('@',CMM.Email,0)) END AS Name  
   FROM CommunityMemberMaster CMM WITH(NOLOCK)   
   LEFT JOIN CommunityMemberProfile CMP WITH(NOLOCK) ON CMP.CommunityMemberID = CMM.CommunityMemberID  
   INNER JOIN CommunityClientMemberTxn CCMT WITH(NOLOCK) ON CCMT.CommunityMemberID = CMM.CommunityMemberID  
   INNER JOIN CommunityClient CC WITH(NOLOCK) ON CC.CommunityClientID = CCMT.CommunityClientID AND CC.ClientID = C.ClientID  
   AND CMM.CommunityMemberID = HABC.Mentor) AS MentorName,  
   (SELECT CASE WHEN CMP.FirstName IS NOT NULL AND CMP.FirstName <> '' THEN CMP.FirstName + ' ' + ISNULL(CMP.LastName,'') ELSE SUBSTRING(CMM.Email, 0, CHARINDEX('@',CMM.Email,0)) END AS Name  
   FROM CommunityMemberMaster CMM WITH(NOLOCK)   
   LEFT JOIN CommunityMemberProfile CMP WITH(NOLOCK) ON CMP.CommunityMemberID = CMM.CommunityMemberID  
   INNER JOIN CommunityClientMemberTxn CCMT WITH(NOLOCK) ON CCMT.CommunityMemberID = CMM.CommunityMemberID  
   INNER JOIN CommunityClient CC WITH(NOLOCK) ON CC.CommunityClientID = CCMT.CommunityClientID AND CC.ClientID = C.ClientID  
   AND CMM.CommunityMemberID = HABC.PeerBuddy) AS PeerBuddyName,  
   Count(0) OVER() AS TotalCount  
  FROM Selection S WITH(NOLOCK)  
  INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID AND MS.ActionTaken = 7  
  INNER JOIN CandidateMaster CM WITH(NOLOCk) ON CM.CandidateID = S.CandidateID  
  INNER JOIN RequirementMaster RM WITH(NOLOCk) ON RM.RequirementID = S.RequirementID  
  INNER JOIN ClientMaster C WITH(NOLOCk) ON C.ClientID = RM.ClientID  
  INNER JOIN JobTitleMaster JT WITH(NOLOCk) ON JT.JobTitleID = RM.JobTitleID  
  LEFT JOIN OfferAcceptedTxn OT WITH(NOLOCK) ON OT.MultipleSelectionID = MS.MultipleSelectionID    
  LEFT JOIN HiringBackgroundAndDrugCheck HABC WITH(NOLOCK) ON HABC.OfferAcceptedID = OT.OfferAcceptedID  
  WHERE CM.CandidateID = @CandidateID  
  
  --Show Provider Details (9942)  
  SELECT   
   CCM.SupportProviderCandidateConnectionID  
   ,SPM.SupportProviderName  
   ,AssignedToName = STUFF(  
                    (  
                        SELECT ', '+ umCAT.DisplayUserName   
                        FROM SupportProviderCandidateAssignTxn CAT WITH(NOLOCK)  
      INNER JOIN UserMaster umCAT WITH(NOLOCK) ON umCAT.UserID = CAT.UserID  
                        WHERE CAT.CandidateID=CCM.CandidateID AND umCAT.SupportProviderID = SPM.SupportProviderID  
        AND IsCandidateAssignActive=1  
          FOR XML PATH('')  
             ), 1, 2, '')  
   ,CCM.IsActive  
   ,CCM.StatusID  
   ,[StatusName] = CASE WHEN CCM.StatusID = 2 THEN 'Connected'  
         WHEN CCM.StatusID = 5 THEN 'Disconnected'  
         END  
   ,CCM.IsProviderEditMyProfile  
   ,CCM.SupportProviderId     
   ,CCM.CandidateID  
   ,StartDate = CCM.CreatedDate  
   ,EndDate = CASE WHEN CCM.IsActive = 0 THEN CCM.ModifiedDate  
       ELSE NULL END  
   ,Cand.ProfileUpdatedOn     
  FROM SupportProviderCandidateConnection CCM WITH (NOLOCK)  
  INNER JOIN CandidateMaster Cand WITH(NOLOCK)  
   ON Cand.CandidateID=CCM.CandidateID  
  INNER JOIN SupportProviderMaster SPM WITH (NOLOCK)   
   ON CCM.SupportProviderID = SPM.SupportProviderID
  WHERE CCM.CandidateID = @CandidateID AND StatusID IN (2,5)  
  ORDER BY CCM.IsActive DESC, CCM.SupportProviderCandidateConnectionId DESC   
  
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH  
  
 SET NOCOUNT OFF;  
END

GO

