CREATE PROCEDURE [dbo].[Beta_usp_Report_Interview]              
-- =============================================                
 -- Author: HARESH KYADA                
 -- Create date : 27-DEC-2019                
 -- Description :  Interview Reprot                
 -- EXEC Beta_usp_Report_Interview 1,10,0,NULL,'"6/19/2025"','2024-12-31',1,1586                
-- =============================================                
--Change History                
--Sr,No         Name               Date              CAB ID/Reason                       Changes                 
-- 2)         Sunil Jadhav       22 Aug 2023         CAB 9796                    ADDED CandidateCurrentStatus column
-- 3)         Vishakha Thorave   19 June 2025        CAB 11437                   Added the interview result case of 'Not Selected' 
-- =============================================                
--declare                
@PageNo INT = 1                
,@PageSize INT = 20                
,@UserID INT = 0                
,@ClientIDs VARCHAR(2000)= null                
,@StartDate DATETIME =NULL-- '2025-10-04'                
,@EndDate DATETIME = NULL--'2025-10-04'               
,@CompanyID TINYINT=1                
,@LogInUserID INT=0                
AS                
BEGIN                  
 BEGIN TRY                  
  SET NOCOUNT ON;                  

  DECLARE @Inhouse INT =0;                  
  DECLARE @InHouseClientID INT=110;                  

  SELECT @Inhouse=UM.PermissionID 
  FROM Permission P WITH(NOLOCK)                   
   INNER JOIN UserPermission UM WITH(NOLOCK)                   
    ON UM.PermissionID=P.PermissionID                   
  WHERE PermissionDescription='HumanResource-IsInHouseAccess' 
    AND UM.UserID=@LogInUserID;                  

  IF @PageSize IS NULL SET @PageSize = 20;                  

  DECLARE @firstRecord INT = (@pageNo - 1) * @pageSize;                  
  DECLARE @IsClient INT=0;                  

  IF (@ClientIDs IS NOT NULL AND LTRIM(RTRIM(@ClientIDs)) <> '' AND @ClientIDs<>'""')                  
    SET @IsClient = 1;                  

  IF @StartDate IS NULL SET @StartDate = CAST(GETDATE() AS DATE);                  
  IF @EndDate IS NULL SET @EndDate = GETDATE();                  

  SELECT 
    ROW_NUMBER() OVER (ORDER BY IM.InterviewID) AS RecordNo,                  
    IM.InterviewID,                  
    MS.SelectionID,                  
    CM.CandidateID,                  
    RM.RequirementID,                  
    CandidateName = ISNULL(CM.FirstName, '') + ' ' + ISNULL(CM.LastName, ''),                  
    CltM.ClientName,                  
    RM.RequirementCode,                  
    JTM.JobTitleText,                  
    COALESCE(RL.City+', ', '')+COALESCE(RL.StateShortName+', ', '')+ISNULL(RL.CountryShortName, '') AS RequirementAddress,                
    ISNULL(TZ.Identifier, 'Eastern Standard Time') AS Identifier,                
    InterviewAppeal = CASE IM.InterviewAppeal                  
        WHEN 1 THEN 'Requested'                  
        WHEN 2 THEN 'Accepted'                  
        WHEN 3 THEN 'Not Accepted' END,                  
    InterviewType = CASE IM.InterviewType                  
        WHEN 1 THEN 'In Person'                  
        WHEN 2 THEN 'Telephonic'                  
        WHEN 3 THEN 'HireVue'                  
        WHEN 4 THEN 'Skype'                  
        WHEN 5 THEN 'Webx'                  
        WHEN 6 THEN 'Microsoft Team'                  
        WHEN 7 THEN 'Zoom' END,                  
    InterviewResult = CASE IRM.InterviewResultID                  
        WHEN 1 THEN 'Pending'                  
        WHEN 2 THEN 'Not Attended'                  
        WHEN 3 THEN 'Completed'                  
        WHEN 4 THEN 'Not Pass Out'                  
        WHEN 5 THEN 'Cancelled'  
        WHEN 9 THEN 'Not Selected'  
        ELSE 'Not Set' END,                  
    CandidateCurrentStatus = CCS.CurrentStatus,                  
    ID.Notes,                
    CandidateFeedback = CF.Feedback,                  
    ClientFeedback = CFC.Feedback,                  
    InterviewDateTime = FORMAT(IM.InterviewDateTime,'MM/dd/yyyy HH:mm'),                  
    HiringMangar.ClientHiringManagerName,                  
    AccountManagerName = ACuser.DisplayUserName,       
    ServiceDeliveryManager = SDMname.DisplayUserName,                  
    BDM = BDMUM.DisplayUserName,                  
    RecruiterName = Recruiter.DisplayUserName,                      
    SearchAssociate = SearchAssociate.DisplayUserName,                  
    InterviewScheduledBy = UMSC.DisplayUserName,                  
    COUNT(1) OVER() as TotalCount,                  
    SMst.StatusName as RequirementStatus                  
  FROM InterviewMaster IM WITH(NOLOCK)                                    
  INNER JOIN InterviewTXN iTxn WITH(NOLOCK)  ON iTxn.InterviewID = IM.InterviewID             
  INNER JOIN MultipleSelection MS WITH(NOLOCK)  ON MS.MultipleSelectionID = iTxn.MultipleSelectionID                  
  INNER JOIN Selection S WITH(NOLOCK)  ON S.SelectionID = MS.SelectionID                  
  INNER JOIN UserMaster UMSC WITH(NOLOCK) ON MS.UserID=UMSC.UserID                  
  INNER JOIN SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID                  
  LEFT JOIN InterviewResultMaster IRM WITH(NOLOCK) ON IRM.InterviewResultID = IM.InterviewResultID                  
  LEFT JOIN CandidateMaster CM WITH(NOLOCK) ON S.CandidateID = CM.CandidateID                  
  LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON S.RequirementID = RM.RequirementID                  
  LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK) ON RM.RequirementID = RUT.RequirementID                  
  LEFT JOIN UserMaster ACuser WITH(NOLOCK) ON ACuser.UserID = RUT.AccountManager                  
  LEFT JOIN UserMaster SDMname WITH(NOLOCK) ON SDMname.UserID=RUT.SDMID                  
  LEFT JOIN RequirementBusinessDevelopmentManagerUserTxn RBDM WITH(NOLOCK) ON RBDM.RequirementID = RM.RequirementID                  
  LEFT JOIN UserMaster BDMUM WITH(NOLOCK) ON BDMUM.UserID = RBDM.BDMUserID                  
  LEFT JOIN ClientMaster CltM WITH(NOLOCK) ON RM.ClientID = CltM.ClientID                  
  LEFT JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID                  
  LEFT JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID                  
  LEFT JOIN StatusMaster SMst WITH(NOLOCK) ON SMst.StatusID = RST.StatusID                  
  LEFT JOIN MultipleSelection MSA WITH(NOLOCK) ON MSA.SelectionID=S.SelectionID AND MSA.ActionTaken=1                  
  LEFT JOIN UserMaster SearchAssociate WITH(NOLOCK) ON SearchAssociate.UserID=MSA.UserID AND SearchAssociate.RoleID IN(10,31,32,37)                  
  LEFT JOIN MultipleSelection MTR WITH(NOLOCK) ON MTR.SelectionID= S.SelectionID AND MTR.ActionTaken = 3                  
  LEFT JOIN UserMaster Recruiter WITH(NOLOCK) ON Recruiter.UserID=MTR.UserID                    
  LEFT JOIN (  
      SELECT ROW_NUMBER() OVER(ORDER BY rhTxn.ClientHiringManagerID) rowNum,  
             CHMM.ClientHiringManagerName, rhTxn.RequirementID                  
      FROM RequirementHiringManagerTxn rhTxn WITH(NOLOCK)                  
      INNER JOIN ClientHiringManagerMaster CHMM WITH(NOLOCK)  
        ON CHMM.ClientHiringManagerID=rhTxn.ClientHiringManagerID                        
   ) HiringMangar ON HiringMangar.rowNum=1 AND HiringMangar.RequirementID=RM.RequirementID                  
  INNER JOIN vw_RequirementLocation RL WITH(NOLOCK) ON RL.RequirementID=RM.RequirementID                
  OUTER APPLY (  
      SELECT TOP 1 [TimeZoneId], InterviewDetailId, InterviewDateTime, InterviewStartTime, Notes  
      FROM InterviewDetail WITH (NOLOCK)  
      WHERE InterviewID = IM.InterviewID  
      ORDER BY InterviewDetailID DESC  
  ) ID                
  LEFT JOIN Timezone TZ WITH (NOLOCK) ON ID.[TimeZoneId] = TZ.Id                
  OUTER APPLY ( -- CandidateCurrentStatus replacement  
      SELECT TOP 1  
        CASE SS1.ActionID                  
          WHEN 7 THEN (SELECT TOP 1 HSM1.HiringStatusText  
                       FROM dbo.OfferAcceptedTxn OA1 WITH (NOLOCK)  
                       INNER JOIN dbo.OfferAcceptedMaster OAC1 WITH (NOLOCK)  
                          ON OA1.OfferAcceptedID = OAC1.OfferAcceptedID  
                       INNER JOIN HiringStatusMaster HSM1 WITH (NOLOCK)  
                          ON OAC1.HiringStatusID=HSM1.HiringStatusID  
                       WHERE OA1.MultipleSelectionID = MS1.MultipleSelectionID  
                       ORDER BY OA1.OfferAcceptedID DESC)                  
          WHEN 6 THEN (SELECT TOP 1 CASE WHEN OAM1.IsOfferReceived = 1  
                                         THEN 'Offer Recieved' ELSE 'Offer Declined' END  
                       FROM dbo.OfferreceivedTxn OAT1 WITH (NOLOCK)  
                       INNER JOIN dbo.OfferreceivedMaster OAM1 WITH (NOLOCK)  
                          ON OAM1.OfferReceivedID = OAT1.OfferReceivedID  
                       WHERE OAT1.MultipleSelectionID = MS1.MultipleSelectionID  
                       ORDER BY OAM1.OfferReceivedID DESC)                  
          WHEN 5 THEN (SELECT TOP 1 CASE IM1.InterviewResultID  
                                       WHEN 1 THEN 'Pending'  
                                       WHEN 2 THEN 'Not Attended'  
                                       WHEN 3 THEN 'Completed'  
                                       WHEN 4 THEN 'Rejected'  
                                       WHEN 5 THEN 'Cancelled'  
                                       WHEN 6 THEN 'Received'  
                                       WHEN 7 THEN 'Accepted' END  
                       FROM InterviewTXN ITXN WITH (NOLOCK)  
                       INNER JOIN InterviewMaster IM1 WITH (NOLOCK)  
                          ON ITXN.InterviewID = IM1.InterviewID  
                       WHERE MS1.MultipleSelectionID = ITXN.MultipleSelectionID  
                       ORDER BY IM1.InterviewID DESC)                  
          ELSE Am1.ActionName END as CurrentStatus                  
      FROM SingleSelection SS1 WITH(NOLOCK)                    
      INNER JOIN MultipleSelection MS1 WITH(NOLOCK) ON SS1.SelectionID = MS1.SelectionID                  
      INNER JOIN ActionMaster Am1 WITH(NOLOCK) on Am1.ActionID=SS1.ActionID                  
      WHERE S.SelectionID = SS1.SelectionID  
      ORDER BY 1 DESC                  
  ) CCS                  
  OUTER APPLY (  
      SELECT STUFF((SELECT ',' + a.CandidateFeedbackDescription  
                    FROM FeedbackFromCandidate a WITH(NOLOCK)  
                    WHERE a.InterviewID = IM.InterviewID  
                    FOR XML PATH('')),1,1,'') as Feedback  
  ) CF                  
  OUTER APPLY (  
      SELECT STUFF((SELECT ',' + a.ClientFeedbackDescription  
                    FROM FeedbackFromClient a WITH(NOLOCK)  
                    WHERE a.InterviewID = IM.InterviewID  
                    FOR XML PATH('')),1,1,'') as Feedback  
  ) CFC                  
  WHERE   
   ((@Inhouse>0) OR ( @Inhouse=0 AND (RM.ClientID<>@InHouseClientID                  
       OR EXISTS (SELECT 1 FROM RequirementAssignTxn a WHERE a.RequirementID = RM.RequirementID AND a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)                  
       OR EXISTS (SELECT 1 FROM RequirementUserTxn a WHERE a.RequirementID = RM.RequirementID AND a.TeamLead= @LogInUserID)                  
       OR EXISTS (SELECT 1 FROM RequirementUserTxn a WHERE a.RequirementID = RM.RequirementID AND a.AccountManager= @LogInUserID)                  
  )))                  
  AND SS.CompanyID=@CompanyID                  
  AND SS.ActionID >=  5 AND MS.ActionTaken = 5                  
  AND SS.ActionID NOT IN (8,9,10)                  
  AND CAST(ID.InterviewDateTime AS DATE) BETWEEN CAST(ISNULL(@StartDate, ID.InterviewDateTime) AS DATE)                  
                                             AND CAST(ISNULL(@EndDate, ID.InterviewDateTime) AS DATE)                  
  AND ((@IsClient=0) OR (@IsClient = 1 AND RM.ClientID in ( SELECT data FROM DBO.Split(@ClientIDs, ','))))                  
  ORDER BY CandidateName ASC                  
  OFFSET @firstRecord ROWS                  
  FETCH NEXT @pageSize ROWS ONLY OPTION (RECOMPILE);                     

  SET NOCOUNT OFF;                  
 END TRY                  
 BEGIN CATCH                  
  EXEC uspErrorHandling;                  
 END CATCH;                  
END;

GO

