
CREATE PROCEDURE [dbo].[Beta_usp_Report_SearchAssociate_Performance_Export]       
      
--Author : Haresh Kyada      
--Created On: 12-25-2019      
--Decription: export Report summsry of SA Performance...      
--Exec Beta_usp_Report_SearchAssociate_Performance_Export 1,0,1,'10/01/2017', '10/30/2017',0,1      
--DECLARE      
--Update History :-        
----------------------------------------------------------------------------------------------------        
--SrNo.   UpdatedDate      UpdatedBy                   Description        
--1.    27 May 2024      Brijesh      Replaced isinternal with isnull(isinternal,0)      
--2.    18 Nov 2024      Brijesh      Resolved nikita count mismatch issue (Commented enddate is null ELSE condition)      
 --3.	02-Dec-2025		 Ravisha		CAB 12036 - change count for submission ,shortlist,interview,offer recieved, hired  
     
@PageNo INT = 1      
,@PageSize INT = 20      
,@Active BIT = 1      
,@StartDate DATETIME = null -- '2021-04-15'      
,@EndDate DATETIME =  null -- '2021-04-16'      
,@UserID INT = 0      
,@CompanyID TINYINT = 1       
,@LogInUserID INT = 0      
,@IsArtie Bit=1      
,@ProgramID INT = 1      
AS      
     BEGIN      
         BEGIN TRY      
         
      
   DECLARE @Inhouse INT =0      
   DECLARE @InHouseClientID INT=110      
      
             IF @StartDate IS NULL      
                 BEGIN      
                     SET @StartDate = DATEADD(q, DATEDIFF(q, 0, GETDATE()), 0);--startdate of current quarter      
                 END;      
             IF @EndDate IS NULL      
                 BEGIN      
                     SET @EndDate = DATEADD(dd, -1, DATEADD(qq, DATEDIFF(qq, 0, GETDATE()) + 1, 0));--enddate of current quarter      
                 END;      
             --ELSE      
             --    BEGIN      
             --        SET @EndDate = DATEADD(DD, 1, @EndDate);      
             --    END;      
           
   --IF(@ProgramID <> 2)      
   BEGIN      
      
   SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)       
   inner join UserPermission UM WITH(NOLOCK)      
    ON UM.PermissionID=P.PermissionID       
  WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID      
      
   SELECT x.UserID, (Select Stuff((      
select ', '+ UM.DisplayUserName from RequirementUserTxn RU with(NOLOCK) INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RU.SDMID       
Where RU.RequirementID = x.RequirementID      
for XML PATH('')),1,1,'')) as SDM      
     ,x.RequirementID      
     ,RM.RequirementCode      
     ,CM.ClientName      
     ,JTM.JobTitleText      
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
     ,COUNT(0) OVER () AS TotalCount       
          
     ,TotalSentEmails = sum(x.TotalSentEmails)      
    ,TotalReadEmails = sum(x.TotalReadEmails)      
    ,TotalReply = sum(x.TotalReply)      
    ,TotalCallSchedule =  (SELECT Count(1)      
       FROM EventsCalendar EC2 WITH(NOLOCK)      
       Inner Join EventsFollowUp EF2 WITH(NOLOCK) ON EF2.EventsCalendarID = EC2.EventsCalendarID      
       Inner Join Selection SS2 WITH(NOLOCK) ON SS2.SelectionID = EF2.SelectionID      
       INNER JOIN FollowUpTypeMaster FTM2 WITH(NOLOCK) ON FTM2.FollowUpTypeID = EF2.FollowUpTypeID      
       INNER JOIN MultipleSelection MS2 WITH(NOLOCK) ON MS2.SelectionID = SS2.SelectionID      
       WHERE SS2.CompanyID=@CompanyID AND MS2.ActionTaken= 1 and MS2.Userid in(x.Userid)      
       AND SS2.RequirementID = x.RequirementID      
     AND CAST(MS2.ActionTakenDate AS DATE)      
            BETWEEN CAST(ISNULL(@StartDate, MS2.ActionTakenDate) AS DATE)       
            AND CAST(ISNULL(@EndDate, MS2.ActionTakenDate) AS DATE)     
       ),      
     TotalCallDone = (      
           
         Select sum(ISCallDone) from          
          (      
          SELECT  Distinct (      
          CASE WHEN (Select top 1 CandidateCallConversationDate from CandidateCallConversationTxn Where CandidateID = ss1.CandidateID and requirementID = ss1.requirementID) >=       
            dateadd(minute,-30, CONCAT(convert(varchar(10) ,StartDate) ,' ', convert(varchar(12), StartTime)) )      
             then 1 else 0 end ) as IsCallDone      
          , EC1.EventsCalendarID      
      
            FROM EventsCalendar EC1 WITH(NOLOCK)      
              INNER JOIN EventsInvitation EI1 WITH(NOLOCK) ON EI1.EventsCalendarID = EC1.EventsCalendarID      
              INNER JOIN EventsFollowUp EF1 WITH(NOLOCK) ON EF1.EventsCalendarID = EC1.EventsCalendarID      
              INNER JOIN Selection SS1 WITH(NOLOCK) ON SS1.SelectionID = EF1.SelectionID      
              INNER JOIN FollowUpTypeMaster FTM1 WITH(NOLOCK) ON FTM1.FollowUpTypeID = EF1.FollowUpTypeID       
              INNER JOIN MultipleSelection MS1 WITH(NOLOCK) ON  MS1.SelectionID = SS1.SelectionID        
              WHERE ss1.CompanyID=@CompanyID AND  MS1.ActionTaken= 1 and MS1.Userid in(x.Userid)        
      AND CAST(MS1.ActionTakenDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, MS1.ActionTakenDate) AS DATE) AND CAST(ISNULL(@EndDate, MS1.ActionTakenDate) AS DATE)      
               AND  SS1.RequirementID = x.RequirementID      
          )X        
         )      
      
   FROM Selection s       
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
         WHERE SubS.CompanyID=@CompanyID AND SubS.PriorityID = 1      
           AND SubS.CandidateID=S.CandidateID      
           and Subs.RequirementID = S.RequirementID      
         )      
     ,CallsMadeByTRTL =(      
        SELECT COUNT(DISTINCT cct.CandidateID)      
          FROM CandidateCallConversationTxn cct  WITH (NOLOCK)      
           INNER JOIN Selection SubS WITH (NOLOCK)       
            ON SubS.CandidateID=cct.CandidateID      
             AND SubS.RequirementID=cct.RequirementID      
          WHERE SubS.CompanyID=@CompanyID AND SubS.PriorityID = 1      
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
     ,Assessment=(SELECT COUNT(0) FROM  MultipleSelection msa  WITH (NOLOCK)       
      WHERE msa.UserID = mf.UserID      
      and msa.SelectionID=s.SelectionID      
   AND CAST(msa.ActionTakenDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, msa.ActionTakenDate) AS DATE) AND CAST(ISNULL(@EndDate, msa.ActionTakenDate) AS DATE)     
     )      
     ,Submission=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK)       
          INNER JOIN SubmissionTXN stxn WITH (NOLOCK)       
           ON ms.MultipleSelectionID = stxn.MultipleSelectionID       
          INNER JOIN SubmissionMaster subm WITH (NOLOCK)       
           ON stxn.SubmissionID = subm.SubmissionID      
        WHERE ms.SelectionID=s.SelectionID     --ms.MultipleSelectionID=mf.MultipleSelectionID       ---changed condition for 12036       
         AND ms.ActionTaken=3 AND subm.SubmissionStatus=2      
        )      
     ,Shortlisted=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK) WHERE  ms.SelectionID=s.SelectionID     --ms.MultipleSelectionID=mf.MultipleSelectionID       ---changed condition for 12036       
       and ms.ActionTaken=4 )      
     ,Interview=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK) WHERE ms.SelectionID=s.SelectionID     --ms.MultipleSelectionID=mf.MultipleSelectionID       ---changed condition for 12036              
       and ms.ActionTaken=5 )      
     ,OfferReceived=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK) WHERE  ms.SelectionID=s.SelectionID     --ms.MultipleSelectionID=mf.MultipleSelectionID       ---changed condition for 12036             
       and ms.ActionTaken=6 )      
     ,Hired=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK) WHERE  ms.SelectionID=s.SelectionID     --ms.MultipleSelectionID=mf.MultipleSelectionID       ---changed condition for 12036            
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
             
           
    FROM Selection s  WITH (NOLOCK)      
     INNER JOIN MultipleSelection ms WITH (NOLOCK) on ms.SelectionID=s.SelectionID      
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
            AND ms.ActionTaken=1      
            AND RoleID IN(10,31,32,37)      
            AND (@IsArtie=1 AND USM.UserID IN(1560) OR(@IsArtie=0 AND USM.UserID NOT IN(1560,1283))) --artie,Trainee SA      
            AND ((@Active = 1 AND USM.IsActive = 1)  OR (@Active = 0 AND 1 = 1))      
            AND ((@UserID = 0 AND 1 = 1) OR (@UserID > 0 AND MS.UserID = @UserID))                  
                
     )mf on mf.MultipleSelectionID=ms.MultipleSelectionID        
   )x on x.SelectionID=s.SelectionID      
    INNER JOIN RequirementMaster RM WITH(NOLOCK)      
       ON rm.RequirementID=x.RequirementID      
      INNER JOIN ClientMaster cm WITH(NOLOCK)      
       ON CM.ClientID=RM.ClientID      
      INNER JOIN JobTitleMaster JTM WITH(NOLOCK)      
       ON JTM.JobTitleID=RM.JobTitleID      
      inner join UserMaster um  WITH(NOLOCK)      
       on um.UserID=x.UserID      
      Where s.CompanyID=@CompanyID AND  ((@Inhouse>0 AND 1=1)      
         OR( @Inhouse=0 AND       
        (RM.ClientID<>@InHouseClientID      
        OR (RM.RequirementID IN (      
        (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)      
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID      
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)      
        ))))      
      GROUP BY x.RequirementID,RM.RequirementCode,CM.ClientName,JTM.JobTitleText,um.DisplayUserName, x.Userid      
   END      

         END TRY      
         BEGIN CATCH      
             EXEC uspErrorHandling;      
         END CATCH;      
     END;

GO

