  
CREATE PROCEDURE [dbo].[Beta_usp_Report_SearchAssociate_Performance]       
--Author : Haresh Kyada      
--Created On: 12-23-2019      
--Decription: View Report summsry of SA Performance...      
--Exec Beta_usp_Report_SearchAssociate_Performance 1,0,1,'08/30/2021', '08/30/2021',0,1,1081,1      
--DECLARE      
--Update History :-        
----------------------------------------------------------------------------------------------------        
--SrNo.   UpdatedDate      UpdatedBy                   Description        
--1.    27 May 2024      Brijesh      Replaced isinternal with isnull(isinternal,0)    
--2.    29 Sep 2025      Brijesh      CAB 12037  
--3.	02-Dec-2025		 Ravisha		CAB 12036 - change count for submission ,shortlist,interview,offer recieved, hired  
      
@PageNo INT = 1      
,@PageSize INT = 20      
,@Active BIT = 1      
,@StartDate DATETIME = NULL -- '2025-12-01'      
,@EndDate DATETIME = NULL --'2025-12-03'      
,@UserID INT = 0      
,@CompanyID TINYINT=1      
,@LogInUserID INT=0      
,@IsArtie BIT=1      
,@ProgramID INT = 0      
AS      
BEGIN      
    BEGIN TRY      
      
         SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;      
        
  DECLARE @Inhouse INT =0      
  DECLARE @InHouseClientID INT=110      
        
  IF @PageSize IS NULL      
   BEGIN      
    SET @PageSize = 20      
   END      
      
  IF @UserID IS NULL      
   BEGIN      
    SET @UserID = 0      
   END      
      
  DECLARE @firstRecord INT      
  SET @firstRecord = (@pageNo - 1) * @pageSize      
      
        IF @StartDate IS NULL      
            BEGIN      
                SET @StartDate = DATEADD(q, DATEDIFF(q, 0, GETDATE()), 0);--startdate of current quarter      
            END;      
      
        IF @EndDate IS NULL      
            BEGIN      
                SET @EndDate = DATEADD(dd, -1, DATEADD(qq, DATEDIFF(qq, 0, GETDATE()) + 1, 0));--enddate of current quarter      
            END;      
        ELSE      
            BEGIN      
                SET @EndDate = DATEADD(DD, 1, @EndDate);      
            END;      
      
  IF @ProgramID <> 2      
  BEGIN      
  SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)       
   inner join UserPermission UM WITH(NOLOCK)      
    ON UM.PermissionID=P.PermissionID       
  WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID      
      
SELECT um.UserID      
   ,um.DisplayUserName      
   ,CallSetBy      
   ,Calls      
   ,RemainingCalls      
   ,Emails      
   ,Assessment      
   ,Submission      
   ,Shortlisted      
   ,Interview      
   ,OfferReceived      
   ,Hires      
   ,TotalSentEmails      
   ,TotalReadEmails       
   ,TotalReply       
   ,TotalCallSchedule       
   ,TotalCallDone       
   ,LocationName      
   ,DateOfJoining       
   ,COUNT(0) OVER () AS TotalCount      
   ,Requirements.RequirementCreated      
   ,RequirementModify.RequirementModified     
       
    
  from UserMaster UM WITH(NOLOCK)      
  LEFT JOIN (      
   SELECT Count(0) as  RequirementCreated,UserID      
    FROM RequirementMaster RM WITH(NOLOCK)      
     INNER JOIN UserMaster UM WITH(NOLOCK)       
      ON UM.UserID=RM.CreatedBy      
     WHERE RM.CompanyID=@CompanyID AND CAST(RM.createdDate as Date)      
      BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)      
     AND Um.RoleID in(10,31,32,37)      
    Group By UserID      
   ) Requirements ON Requirements.UserID=Um.UserID      
  LEFT JOIN (      
   SELECT Count(0) as  RequirementModified,RM.CreatedBy as UserID      
    FROM RequirementStatusCommentTxn RM WITH(NOLOCK)      
  INNER JOIN RequirementMaster RMs WITH(NOLOCK)  
   ON RMs.RequirementID=RM.RequirementID  
     INNER JOIN UserMaster UM WITH(NOLOCK)       
      ON UM.UserID=RM.CreatedBy      
     WHERE RMS.CompanyID=@CompanyID AND CAST(RM.CreatedDate as Date)      
      BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)      
     AND Um.RoleID in(10,31,32,37)      
    Group By RM.CreatedBy      
   ) RequirementModify ON RequirementModify.UserID=Um.UserID      
  LEFT JOIN (      
   SELECT       
    x.UserID      
    ,um.DisplayUserName      
     ,CallSetBy=sum(x.TotalCallsSetBySA)      
     ,Calls=sum(x.CallsMadeByTRTL)      
     ,RemainingCalls=sum(x.TotalCallsSetBySA)-sum(x.CallsMadeByTRTL)      
     ,Emails=sum(x.EmailSent)      
     ,Assessment=sum(x.Assessment)      
     ,Submission=sum(x.Submission)      
     ,Shortlisted=sum(x.Shortlisted)      
     ,Interview=sum(x.Interview)      
     ,OfferReceived=sum(x.OfferReceived)      
     ,Hires=sum(x.Hired)      
      
    ,TotalSentEmails = sum(x.TotalSentEmails)      
    ,TotalReadEmails = sum(x.TotalReadEmails)      
    ,TotalReply = sum(x.TotalReply)      
    ,TotalCallSchedule =  (SELECT Count(1)      
       FROM EventsCalendar EC2 WITH(NOLOCK)      
       Inner Join EventsFollowUp EF2 WITH(NOLOCK) ON EF2.EventsCalendarID = EC2.EventsCalendarID      
       Inner Join Selection SS2 WITH(NOLOCK) ON SS2.SelectionID = EF2.SelectionID      
       INNER JOIN FollowUpTypeMaster FTM2 WITH(NOLOCK) ON FTM2.FollowUpTypeID = EF2.FollowUpTypeID      
       INNER JOIN MultipleSelection MS2 WITH(NOLOCK) ON MS2.SelectionID = SS2.SelectionID      
       WHERE MS2.ActionTaken= 1 and MS2.Userid in(x.Userid)      
       AND SS2.CompanyID = @CompanyID  
       AND  CAST(MS2.ActionTakenDate AS DATE)      
            BETWEEN CAST(ISNULL(@StartDate, MS2.ActionTakenDate) AS DATE)       
            AND CAST(ISNULL(@EndDate, MS2.ActionTakenDate) AS DATE)      
       ),      
     TotalCallDone = sum (x.totalCallDone) -1      
         
      
     ,LM.LocationName      
     ,DateOfJoining = (      
        SELECT TOP 1 UserActiveFromDate      
        FROM UserActiveFrom UAF WITH (NOLOCK)      
        WHERE UAF.UserID = X.UserID      
        )      
  FROM Selection s  WITH (NOLOCK)      
  INNER JOIN (      
  SELECT s.RequirementID      
   ,ms.ActionTakenDate      
   ,ms.ActionTaken      
   ,mf.MultipleSelectionID      
   ,mf.UserID      
   ,ms.SelectionID      
   ,TotalCallsSetBySA =(      
       SELECT COUNT(SubS.PriorityID)      
        FROM Selection SubS WITH (NOLOCK)               
       WHERE SubS.PriorityID = 1      
         AND SubS.CandidateID = S.CandidateID      
         AND SubS.RequirementID = S.RequirementID      
       )      
   ,CallsMadeByTRTL =(      
      SELECT COUNT(DISTINCT cct.CandidateID)      
        FROM CandidateCallConversationTxn cct WITH (NOLOCK)      
         INNER JOIN Selection SubS WITH (NOLOCK)       
          ON SubS.CandidateID=cct.CandidateID      
           AND SubS.RequirementID=cct.RequirementID      
        WHERE SubS.PriorityID = 1      
         AND SubS.RequirementID =S.RequirementID      
         AND SubS.CandidateID=S.CandidateID       
       )      
   ,EmailSent=(SELECT COUNT(etc.EmailToCandidateID)      
                 FROM  EmailToCandidate etc WITH (NOLOCK)       
         INNER JOIN EmailToCandidateTxn ECT WITH(NOLOCK)       
          ON ETC.EmailToCandidateID = ECT.EmailToCandidateID      
                  WHERE etc.UserID = mf.UserID      
          AND etc.RequirementID=S.RequirementID      
          AND ECT.CandidateID=S.CandidateID       
         )       
   ,Assessment=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK)       
      WHERE mf.UserID=ms.UserID       
      and ms.SelectionID=s.SelectionID       
      AND CAST(ms.ActionTakenDate AS DATE)      
       BETWEEN CAST(ISNULL(@StartDate, ms.ActionTakenDate) AS DATE)       
       AND CAST(ISNULL(@EndDate, ms.ActionTakenDate) AS DATE)            
      )      
   ,Submission=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK)       
        INNER JOIN SubmissionTXN stxn WITH (NOLOCK)       
         ON ms.MultipleSelectionID = stxn.MultipleSelectionID       
        INNER JOIN SubmissionMaster subm WITH (NOLOCK)       
         ON stxn.SubmissionID = subm.SubmissionID      
      WHERE ms.SelectionID=s.SelectionID --ms.MultipleSelectionID=mf.MultipleSelectionID       ---changed condition for 12036       
       AND ms.ActionTaken=3 AND subm.SubmissionStatus=2      
      )      
   ,Shortlisted=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK) WHERE  ms.SelectionID=s.SelectionID --ms.MultipleSelectionID=mf.MultipleSelectionID       ---changed condition for 12036     
			and ms.ActionTaken=4 )      
   ,Interview=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK)  WHERE ms.SelectionID=s.SelectionID --ms.MultipleSelectionID=mf.MultipleSelectionID       ---changed condition for 12036           
     and ms.ActionTaken=5 )      
   ,OfferReceived=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK)  WHERE ms.SelectionID=s.SelectionID --ms.MultipleSelectionID=mf.MultipleSelectionID       ---changed condition for 12036         
     and ms.ActionTaken=6 )      
   ,Hired=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK)  WHERE  ms.SelectionID=s.SelectionID --ms.MultipleSelectionID=mf.MultipleSelectionID       ---changed condition for 12036           
     and ms.ActionTaken=7 )      
    ,TotalSentEmails = (Select Count(1)        
       from EmailToCandidateTxn ECT5 WITH(NOLOCK)      
       INNER JOIN EmailToCandidate EC5 WITH(NOLOCK) on ECT5.EmailToCandidateID = EC5.EmailToCandidateID      
       where EC5.RequirementID = s.RequirementID and ECT5.CandidateID = S.CandidateID      
       AND EC5.Userid = mf.Userid),      
    TotalReadEmails = (Select Count(1)       
       from EmailToCandidateTxn ECT4 WITH(NOLOCK)      
       INNER JOIN EmailToCandidate EC4 WITH(NOLOCK) on ECT4.EmailToCandidateID = EC4.EmailToCandidateID      
       Left JOIN EmailToCandidateReadFlag ECR4 WITH(NOLOCK) ON ECT4.EmailToCandidateTxnID = ECR4.EmailToCandidateTxnID      
       where EC4.RequirementID = S.RequirementID and ECT4.CandidateID = S.CandidateID      
       and ECR4.EmailReadDate is not null       
       AND EC4.Userid = Mf.Userid),      
    TotalReply = (Select Count(1) as TotalReply      
       from EmailSendReceiveTxn ESR3 WITH(NOLOCK)      
       INNER JOIN EmailToCandidateTxn ETCT3 WITH(NOLOCK) ON ESR3.EmailToCandidateTxnID = ETCT3.EmailToCandidateTxnID      
       INNER JOIN EmailToCandidate EC3 WITH(NOLOCK) ON EC3.EmailToCandidateID = ETCT3.EmailToCandidateID      
       where  EC3.RequirementID = S.RequirementID   and ETCT3.CandidateID = S.CandidateID      
       AND EC3.Userid = Mf.Userid)      
    ,TotalCallDone =     
  (Select Count(CCC.CandidateCallConversationTxnID)    
  FROM EventsCalendar EC1 WITH(NOLOCK)      
              INNER JOIN EventsInvitation EI1 WITH(NOLOCK) ON EI1.EventsCalendarID = EC1.EventsCalendarID      
              INNER JOIN EventsFollowUp EF1 WITH(NOLOCK) ON EF1.EventsCalendarID = EC1.EventsCalendarID      
              INNER JOIN Selection SS1 WITH(NOLOCK) ON SS1.SelectionID = EF1.SelectionID      
              INNER JOIN MultipleSelection MS1 WITH(NOLOCK) ON  MS1.SelectionID = SS1.SelectionID      
     INNER JOIN CandidateCallConversationTxn CCC WITH(NOLOCK) ON CCC.CandidateID = ss1.CandidateID and CCC.requirementID = ss1.requirementID    
              WHERE   MS1.ActionTaken = 1 and MS1.Userid in (mf.Userid)        
               AND CAST(MS1.ActionTakenDate AS DATE)      
                      BETWEEN CAST(ISNULL(@StartDate, MS1.ActionTakenDate) AS DATE)       
                      AND CAST(ISNULL(@EndDate, MS1.ActionTakenDate) AS DATE)      
    --AND CandidateCallConversationDate >= dateadd(minute,-30, CONCAT(convert(varchar(10) ,EC1.StartDate) ,' ', convert(varchar(12), EC1.StartTime)) )    
    AND SS1.CandidateID = s.CandidateID and SS1.RequirementID = s.RequirementID    
    )     
      
      
  FROM Selection s WITH (NOLOCK)       
   INNER JOIN MultipleSelection ms  WITH (NOLOCK) ON ms.SelectionID=s.SelectionID      
   INNER JOIN (      
    SELECT msmax.MultipleSelectionID,       
        ms.SelectionID,      
        ms.UserID,      
        msmax.ActionTakenDate,      
        msmax.ActionTaken      
        FROM MultipleSelection MS WITH(nolock)      
         INNER JOIN Selection s WITH(nolock) on s.SelectionID=ms.SelectionID      
         INNER JOIN (      
          SELECT SelectionID=MAX(selectionID)      
          ,MultipleSelectionID=MAX(MSmax.MultipleSelectionID)      
          ,ActionTakenDate=MAX(ActionTakenDate)      
          ,ActionTaken=MAX(MSmax.ActionTaken)      
           From MultipleSelection MSmax WITH(NOLOCK)      
           INNER Join(      
                SELECT ROW_NUMBER() OVER(Partition by Selectionid order by  MSmax1.ActionTakenDate desc) RN,    
                MultipleSelectionID, MSmax1.ActionTaken      
                From MultipleSelection MSmax1 WITH(NOLOCK)      
                WHERE CAST(MSmax1.ActionTakenDate AS DATE)      
                BETWEEN CAST(ISNULL(@StartDate, MSmax1.ActionTakenDate) AS DATE)       
                AND CAST(ISNULL(@EndDate, MSmax1.ActionTakenDate) AS DATE)  ) X1      
                ON X1.MultipleSelectionID = MSmax.MultipleSelectionID and X1.RN = 1      
            WHERE CAST(MSmax.ActionTakenDate AS DATE)      
            BETWEEN CAST(ISNULL(@StartDate, MSmax.ActionTakenDate) AS DATE)       
            AND CAST(ISNULL(@EndDate, MSmax.ActionTakenDate) AS DATE)                 
          GROUP BY SelectionID      
         )msmax ON msmax.SelectionID=ms.SelectionID      
         INNER JOIN UserMaster USM WITH(NOLOCK) ON MS.UserID = USM.UserID      
         WHERE Ms.CompanyID=@CompanyID      
          AND RoleID IN(10,31,32,37 )      
          AND ((@Active = 1 AND USM.IsActive = 1)  OR (@Active = 0 AND 1 = 1))      
          AND ((@UserID = 0 AND 1 = 1) OR (@UserID > 0 AND MS.UserID = @UserID))      
          AND ms.ActionTaken=1      
                
    )mf on mf.MultipleSelectionID=ms.MultipleSelectionID        
   )x on  x.SelectionID=s.SelectionID      
   INNER JOIN RequirementMaster RM WITH(NOLOCK)      
      ON rm.RequirementID=x.RequirementID      
     INNER JOIN ClientMaster cm WITH(NOLOCK)      
      ON CM.ClientID=RM.ClientID      
     INNER JOIN JobTitleMaster JTM WITH(NOLOCK)      
      ON JTM.JobTitleID=RM.JobTitleID      
     inner join UserMaster um  WITH(NOLOCK)      
      on um.UserID=x.UserID      
     inner join LocationMaster LM WITH(NOLOCK)       
      ON LM.LocationID = um.LocationID      
     Where ((@Inhouse>0 AND 1=1)      
         OR( @Inhouse=0 AND       
        (RM.ClientID<>@InHouseClientID      
        OR (RM.RequirementID IN (      
        (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)      
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID      
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)      
        ))))      
     GROUP BY x.UserID,um.DisplayUserName,LM.LocationName      
    )users on users.UserID=um.UserID   
 INNER JOIN USerCompanyTxn UCT ON UCT.USerID=um.UserID   
  
     WHERE UCT.CompanyID=@CompanyID AND  RoleID IN(10,31,32,37)      
     AND (@IsArtie=1 AND UM.UserID IN(1560) OR(@IsArtie=0 AND UM.UserID NOT IN(1560,1283))) --artie,Trainee SA      
     AND ((@Active = 1 AND UM.IsActive = 1)  OR (@Active = 0 AND 1 = 1))      
     AND ((@UserID = 0 AND 1 = 1) OR (@UserID > 0 AND UM.UserID = @UserID))      
    ORDER BY UM.DISPLAYUSERNAME ASC OFFSET @firstRecord Rows      
   FETCH NEXT @pageSize Rows ONLY      
   OPTION (RECOMPILE);      
    
    
  END      
  ELSE      
  BEGIN      
  SELECT TOP 1 @LogInUserID = UserID From UserMaster WITH (NOLOCK) WHERE UserEmail =       
  (SELECT TOP 1 UserEmail FROM UserMaster WITH (NOLOCK) WHERE UserID = @LogInUserID);      
      
  SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)       
   inner join UserPermission UM WITH(NOLOCK)      
    ON UM.PermissionID=P.PermissionID       
  WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID      
      
     
       select um.UserID      
   ,um.DisplayUserName      
   ,CallSetBy      
   ,Calls      
   ,RemainingCalls      
   ,Emails      
   ,Assessment      
   ,Submission      
   ,Shortlisted      
   ,Interview      
   ,OfferReceived      
   ,Hires      
   ,TotalSentEmails      
   ,TotalReadEmails       
   ,TotalReply       
   ,TotalCallSchedule       
   ,TotalCallDone       
   ,LocationName      
   ,DateOfJoining       
   ,COUNT(0) OVER () AS TotalCount      
   ,Requirements.RequirementCreated      
   ,RequirementModify.RequirementModified      
  from UserMaster UM WITH(NOLOCK)      
  LEFT JOIN (      
   SELECT Count(0) as RequirementCreated,UserID      
    FROM RequirementMaster RM WITH(NOLOCK)      
     INNER JOIN (SELECT USERID FROM UserMaster UM WITH(NOLOCK)       
     INNER JOIN RoleMaster RLM WITH (NOLOCK) ON UM.Roleid = RLM.RoleID AND RLM.CompanyUserTypeID = 1 AND ISNULL(UM.IsInternal,0) = 0      
     ) UM      
      ON UM.UserID=RM.CreatedBy      
     WHERE  RM.CompanyID=@CompanyID AND CAST(RM.createdDate as Date)      
      BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)      
     --AND Um.RoleID in(10,31,32,37)      
    Group By UserID      
   ) Requirements ON Requirements.UserID=Um.UserID      
  LEFT JOIN (      
   SELECT Count(0) as  RequirementModified,RM.ModifiedBy as UserID      
    FROM RequirementMaster RM WITH(NOLOCK)      
     INNER JOIN (SELECT USERID FROM UserMaster UM WITH(NOLOCK)       
     INNER JOIN RoleMaster RLM WITH (NOLOCK) ON UM.Roleid = RLM.RoleID AND RLM.CompanyUserTypeID = 1 AND ISNULL(UM.IsInternal,0) = 0      
     ) UM ON UM.UserID=RM.ModifiedBy      
     WHERE  RM.CompanyID=@CompanyID AND CAST(RM.ModifiedDate as Date)       
      BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)      
      Group By RM.ModifiedBy      
   ) RequirementModify ON RequirementModify.UserID=Um.UserID      
  LEFT JOIN (      
   SELECT       
    x.UserID      
    ,um.DisplayUserName      
     ,CallSetBy=sum(x.TotalCallsSetBySA)      
     ,Calls=sum(x.CallsMadeByTRTL)      
     ,RemainingCalls=sum(x.TotalCallsSetBySA)-sum(x.CallsMadeByTRTL)      
     ,Emails=sum(x.EmailSent)      
     ,Assessment=sum(x.Assessment)      
     ,Submission=sum(x.Submission)      
     ,Shortlisted=sum(x.Shortlisted)      
     ,Interview=sum(x.Interview)      
     ,OfferReceived=sum(x.OfferReceived)      
     ,Hires=sum(x.Hired)      
      
    ,TotalSentEmails = sum(x.TotalSentEmails)      
    ,TotalReadEmails = sum(x.TotalReadEmails)      
    ,TotalReply = sum(x.TotalReply)      
    ,TotalCallSchedule = 0 ,      
     
     TotalCallDone = sum (x.totalCallDone) - 1      
     ,LM.LocationName      
     ,DateOfJoining = (      
        SELECT TOP 1 UserActiveFromDate      
        FROM UserActiveFrom UAF WITH (NOLOCK)      
        WHERE UAF.UserID = X.UserID      
        )      
  FROM Selection s  WITH (NOLOCK)      
  INNER JOIN (      
  SELECT s.RequirementID      
   ,ms.ActionTakenDate      
   ,ms.ActionTaken      
   ,mf.MultipleSelectionID      
   ,mf.UserID      
   ,ms.SelectionID      
   ,TotalCallsSetBySA =(      
       SELECT COUNT(SubS.PriorityID)      
        FROM Selection SubS WITH (NOLOCK)               
       WHERE SubS.PriorityID = 1      
         AND SubS.CandidateID = S.CandidateID      
         AND SubS.RequirementID = S.RequirementID      
       )      
   ,CallsMadeByTRTL =(      
      SELECT COUNT(DISTINCT cct.CandidateID)      
        FROM CandidateCallConversationTxn cct WITH (NOLOCK)      
         INNER JOIN Selection SubS WITH (NOLOCK)       
          ON SubS.CandidateID=cct.CandidateID      
           AND SubS.RequirementID=cct.RequirementID      
        WHERE SubS.PriorityID = 1      
         AND SubS.RequirementID =S.RequirementID      
         AND SubS.CandidateID=S.CandidateID       
       )      
   ,EmailSent=(SELECT COUNT(etc.EmailToCandidateID)      
                 FROM EmailToCandidate etc WITH (NOLOCK)       
         INNER JOIN EmailToCandidateTxn ECT WITH(NOLOCK)       
          ON ETC.EmailToCandidateID = ECT.EmailToCandidateID      
                  WHERE etc.UserID = mf.UserID      
          AND etc.RequirementID=S.RequirementID      
          AND ECT.CandidateID=S.CandidateID       
         )       
   ,Assessment=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK)       
      WHERE mf.UserID=ms.UserID       
      and ms.SelectionID=s.SelectionID       
      AND CAST(ms.ActionTakenDate AS DATE)      
       BETWEEN CAST(ISNULL(@StartDate, ms.ActionTakenDate) AS DATE)       
     AND CAST(ISNULL(@EndDate, ms.ActionTakenDate) AS DATE)            
      )      
   ,Submission=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK)       
        INNER JOIN SubmissionTXN stxn WITH (NOLOCK)       
         ON ms.MultipleSelectionID = stxn.MultipleSelectionID       
        INNER JOIN SubmissionMaster subm WITH (NOLOCK)       
         ON stxn.SubmissionID = subm.SubmissionID      
      WHERE ms.MultipleSelectionID=mf.MultipleSelectionID       
       AND ms.ActionTaken=3 AND subm.SubmissionStatus=2      
      )      
   ,Shortlisted=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK) WHERE ms.MultipleSelectionID=mf.MultipleSelectionID       
     and ms.ActionTaken=4 )      
   ,Interview=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK)  WHERE ms.MultipleSelectionID=mf.MultipleSelectionID       
     and ms.ActionTaken=5 )      
   ,OfferReceived=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK)  WHERE ms.MultipleSelectionID=mf.MultipleSelectionID       
     and ms.ActionTaken=6 )      
   ,Hired=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK)  WHERE ms.MultipleSelectionID=mf.MultipleSelectionID       
     and ms.ActionTaken=7 )      
    ,TotalSentEmails = (Select Count(1)        
       from EmailToCandidateTxn ECT5 WITH(NOLOCK)      
       INNER JOIN EmailToCandidate EC5 WITH(NOLOCK) on ECT5.EmailToCandidateID = EC5.EmailToCandidateID      
       where EC5.RequirementID = s.RequirementID and ECT5.CandidateID = S.CandidateID      
       AND EC5.Userid = mf.Userid),      
    TotalReadEmails = (Select Count(1)       
       from EmailToCandidateTxn ECT4 WITH(NOLOCK)      
       INNER JOIN EmailToCandidate EC4 WITH(NOLOCK) on ECT4.EmailToCandidateID = EC4.EmailToCandidateID      
       Left JOIN EmailToCandidateReadFlag ECR4 WITH(NOLOCK) ON ECT4.EmailToCandidateTxnID = ECR4.EmailToCandidateTxnID      
       where EC4.RequirementID = S.RequirementID and ECT4.CandidateID = S.CandidateID      
       and ECR4.EmailReadDate is not null       
       AND EC4.Userid = Mf.Userid),      
    TotalReply = (Select Count(1) as TotalReply      
       from EmailSendReceiveTxn ESR3 WITH(NOLOCK)      
       INNER JOIN EmailToCandidateTxn ETCT3 WITH(NOLOCK) ON ESR3.EmailToCandidateTxnID = ETCT3.EmailToCandidateTxnID      
       INNER JOIN EmailToCandidate EC3 WITH(NOLOCK) ON EC3.EmailToCandidateID = ETCT3.EmailToCandidateID      
       where  EC3.RequirementID = S.RequirementID   and ETCT3.CandidateID = S.CandidateID      
       AND EC3.Userid = Mf.Userid)      
    ,TotalCallDone = 0      
     
  FROM Selection s WITH (NOLOCK)       
   INNER JOIN MultipleSelection ms  WITH (NOLOCK) ON ms.SelectionID=s.SelectionID      
   INNER JOIN (      
    SELECT msmax.MultipleSelectionID,       
        ms.SelectionID,      
        ms.UserID,      
        msmax.ActionTakenDate,      
        msmax.ActionTaken      
        FROM MultipleSelection MS WITH(nolock)      
         INNER JOIN Selection s WITH(nolock) on s.SelectionID=ms.SelectionID      
         INNER JOIN (      
          SELECT SelectionID=MAX(selectionID)      
          ,MultipleSelectionID=MAX(MSmax.MultipleSelectionID)      
          ,ActionTakenDate=MAX(ActionTakenDate)      
          ,ActionTaken=MAX(MSmax.ActionTaken)      
           From MultipleSelection MSmax WITH(NOLOCK)      
           INNER Join(      
                SELECT ROW_NUMBER() OVER(Partition by Selectionid order by  MSmax1.ActionTaken desc) RN,       
                MultipleSelectionID, MSmax1.ActionTaken      
                From MultipleSelection MSmax1 WITH(NOLOCK)      
                WHERE MSmax1.CompanyID=@CompanyID AND  CAST(MSmax1.ActionTakenDate AS DATE)      
                BETWEEN CAST(ISNULL(@StartDate, MSmax1.ActionTakenDate) AS DATE)       
                AND CAST(ISNULL(@EndDate, MSmax1.ActionTakenDate) AS DATE)  ) X1      
                ON X1.MultipleSelectionID = MSmax.MultipleSelectionID and X1.RN = 1      
            WHERE   CAST(MSmax.ActionTakenDate AS DATE)      
       BETWEEN CAST(ISNULL(@StartDate, MSmax.ActionTakenDate) AS DATE)       
            AND CAST(ISNULL(@EndDate, MSmax.ActionTakenDate) AS DATE)                 
          GROUP BY SelectionID      
         )msmax ON msmax.SelectionID=ms.SelectionID      
         INNER JOIN (SELECT USERID, IsActive FROM UserMaster UM WITH(NOLOCK)       
         INNER JOIN RoleMaster RLM WITH (NOLOCK) ON UM.Roleid = RLM.RoleID AND RLM.CompanyUserTypeID = 1       
         AND ISNULL(UM.IsInternal,0) = 0      
         ) USM ON MS.UserID = USM.UserID      
         WHERE MS.CompanyID=@CompanyID      
          AND ((@Active = 1 AND USM.IsActive = 1)  OR (@Active = 0 AND 1 = 1))      
          AND ((@UserID = 0 AND 1 = 1) OR (@UserID > 0 AND MS.UserID = @UserID))      
          AND ms.ActionTaken=2      
                
    )mf on mf.MultipleSelectionID=ms.MultipleSelectionID        
   )x on  x.SelectionID=s.SelectionID      
   INNER JOIN RequirementMaster RM WITH(NOLOCK)      
      ON rm.RequirementID=x.RequirementID      
     INNER JOIN ClientMaster cm WITH(NOLOCK)      
      ON CM.ClientID=RM.ClientID      
     INNER JOIN JobTitleMaster JTM WITH(NOLOCK)      
      ON JTM.JobTitleID=RM.JobTitleID      
     INNER JOIN (SELECT UM.USERID, UM.LocationID, um.DisplayUserName FROM UserMaster UM WITH(NOLOCK)       
     INNER JOIN RoleMaster RLM WITH (NOLOCK) ON UM.Roleid = RLM.RoleID AND RLM.CompanyUserTypeID = 1       
     AND ISNULL(UM.IsInternal,0) = 0) um      
      on um.UserID=x.UserID      
     inner join LocationMaster LM WITH(NOLOCK)       
      ON LM.LocationID = um.LocationID      
     Where  RM.CompanyID=@CompanyID AND ((@Inhouse>0 AND 1=1)      
         OR( @Inhouse=0 AND       
        (RM.ClientID<>@InHouseClientID      
        OR (RM.RequirementID IN (      
        (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)      
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID      
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)      
        ))))      
     GROUP BY x.UserID,um.DisplayUserName,LM.LocationName      
    ) users on users.UserID=um.UserID      
    INNER JOIN RoleMaster RLM WITH (NOLOCK) ON UM.Roleid = RLM.RoleID AND RLM.CompanyUserTypeID = 1       
         AND ISNULL(UM.IsInternal,0) = 0      
     WHERE      
     RLM.RoleID IN (10,31,32,37) AND       
     (@IsArtie=1 AND UM.UserID IN(1560) OR(@IsArtie=0 AND UM.UserID NOT IN(1560,1283))) --artie,Trainee SA      
     AND ((@Active = 1 AND UM.IsActive = 1)  OR (@Active = 0 AND 1 = 1))      
     AND ((@UserID = 0 AND 1 = 1) OR (@UserID > 0 AND UM.UserID = @UserID))      
    ORDER BY UM.DISPLAYUSERNAME ASC OFFSET @firstRecord Rows      
   FETCH NEXT @pageSize Rows ONLY      
   OPTION (RECOMPILE);      
 END  
    END TRY      
    BEGIN CATCH      
        EXEC uspErrorHandling;      
    END CATCH;      
END;

GO

