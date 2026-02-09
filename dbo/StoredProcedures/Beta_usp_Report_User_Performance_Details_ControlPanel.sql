
CREATE PROCEDURE [dbo].[Beta_usp_Report_User_Performance_Details_ControlPanel]    
----Author : Sandip Patel   
----Created On: 11-03-2025    
----Decription: Summary Report of TR Performance detials.     
----Parameters: Exec [Beta_usp_Report_User_Performance_Details_ControlPanel]    
--DECLARE  
@CompanyID TINYINT=1    
AS    
BEGIN      
 BEGIN TRY    
  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;    
  SET NOCOUNT ON;    
      
   
  
  DECLARE @Inhouse INT =0, @Active BIT = 1    
   ,@StartDate DATETIME = NULL --- '2025-05-01' ---'2017-06-05'    
   ,@EndDate DATETIME =  NULL --- '2025-05-15' --- '2017-06-10'    
   ,@LogInUserID INT=55     
  DECLARE @InHouseClientID INT=110    
    
  IF @StartDate IS NULL    
   BEGIN    
    SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 365, GETDATE()))    
   END    
    
  IF @EndDate IS NULL    
   BEGIN    
    SET @EndDate = GETDATE()    
   END;    
    
  SET @StartDate = dateadd(d, datediff(d, 0, @StartDate), 0)       
  SET @EndDate=DATEADD(ms, 86399997,convert(varchar(12), @EndDate ,101))    
    
  SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)     
   inner join UserPermission UM WITH(NOLOCK)    
    ON UM.PermissionID = P.PermissionID     
  WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID    
     
      IF object_id('tempdb..#UserListWithGoal') IS NOT NULL    
          BEGIN    
            DROP TABLE #UserListWithGoal    
          END   
      IF object_id('tempdb..#ReqAssing') IS NOT NULL    
          BEGIN    
            DROP TABLE #ReqAssing    
          END       
      IF object_id('tempdb..#Actions') IS NOT NULL    
          BEGIN    
            DROP TABLE #Actions    
          END       
      
                
--user goal           
   DECLARE @Weeks table(Dates datetime,theDayName varchar(20),DayofWkNum int)          
   DECLARE @DateWiseGoals TABLE(UserID INT,SubmissionGoal decimal(18,8) ,HiresGoal decimal(18,8),InterviewGoal decimal(18,8),GPGoal decimal(18,8))          
   DECLARE @DateWiseGoalstmp TABLE(UserID INT,SubmissionGoal decimal(18,8) ,HiresGoal decimal(18,8),InterviewGoal decimal(18,8),GPGoal decimal(18,8), GoalStartDate DATETIME, GoalEndDate DATETIME)          
    Declare @vl decimal(5,2) = 0.00          
   Select @vl =   dbo.UDF_GetWorkDaysRemoveWeekend(@StartDate, @EndDate);          
    
                    
     ;with AAA as (          
    Select *, CASE WHEN GoalDuration  = 3 THEN 20.00 WHEN GoalDuration  = 2 THEN (20.00/4.00)          
      WHEN GoalDuration  = 1 THEN 1.0 END Vl,                
      @StartDate as StartDate  ,          
      CASE WHEN @StartDate > GoalStartDate THEN @StartDate          
         WHEN   @StartDate <= GoalStartDate  THEN GoalStartDate  END  SDT,           
      CASE WHEN @EndDate > GoalEndDate THEN GoalEndDate          
         WHEN   @EndDate <= GoalEndDate  THEN @EndDate  END EDT,          
      [dbo].[udf_GetGoalDays]( @vl, GoalStartDate,          
         (CASE WHEN @StartDate > GoalStartDate THEN @StartDate          
         WHEN   @StartDate <= GoalStartDate  THEN GoalStartDate  END ),           
         (CASE WHEN @EndDate > GoalEndDate THEN GoalEndDate          
         WHEN   @EndDate <= GoalEndDate  THEN @EndDate  END)) as dd            
          
       from userperformancegoals  where           
      ((@EndDate between  GoalStartDate and GoalEndDate OR @StartDate  between  GoalStartDate and GoalEndDate)          
     OR (GoalStartDate between @StartDate and @EndDate or GoalEndDate between @StartDate and @EndDate))          
	 AND UserID != 1281
     AND EXISTS (Select 1  from UserMaster t where t.Userid  = userperformancegoals.Userid  
  AND RoleID IN(8,35,36,13,14,28,12)   )             
        ) , cte1 as (          
        Select UserID,           
        ((SubmissionGoal /(CASE WHEN Vl<= 0 THEN 1.00 ELSE Vl END)) * dd) as SubmissionGoal,           
        ((InterviewGoal /(CASE WHEN Vl<= 0 THEN 1.00 ELSE Vl END)) * dd) as InterviewGoal,           
        ((StartGoal /(CASE WHEN Vl<= 0 THEN 1.00 ELSE Vl END)) * dd) as StartGoal,           
        ((GPGoal /(CASE WHEN Vl<= 0 THEN 1.00 ELSE Vl END)) * dd) as GPGoal, GoalStartDate, GoalEndDate           
        from AAA          
        )          
     INSERT INTO @DateWiseGoals(UserID,SubmissionGoal,InterviewGoal,HiresGoal,GPGoal)          
      Select  UserID ,          
      sum(SubmissionGoal)   as SubmissionGoal,          
      sum(InterviewGoal)   as InterviewGoal,          
      sum(StartGoal)  as StartGoal,          
      sum(GPGoal)  as GPGoal           
       FROM cte1           
       Group by Userid         
      order by UserID         
    
  
 SELECT um.UserID      
    ,um.DisplayUserName       
    --,UserRoles=userRoles.RoleName      
    --,TeamLead = TLUM.DisplayUserName         
    --,UserActiveFrom.UserActiveFromDAte As DateOfJoining      
    --,LM.LocationName AS [Location]      
    ,TotalSubmissionGoals=CAST(DWG.SubmissionGoal AS NUMERIC(10,2))             
    ,TotalInterviewGoals=CAST(DWG.InterviewGoal AS NUMERIC(10,2))            
    ,TotalHiresGoals=CAST(DWG.HiresGoal AS NUMERIC(10,2))              
    ,TotalGPGoal=CAST(DWG.GPGoal AS NUMERIC(10,2))      
    ,uct.CompanyID    
    INTO #UserListWithGoal  
  FROM UserMaster UM WITH (NOLOCK)     
      INNER JOIN @DateWiseGoals DWG ON DWG.UserID = UM.UserID      
      LEFT JOIN ( SELECT MIN(UserActiveFromDate) UserActiveFromDate, UAF.UserID            
      FROM UserActiveFrom UAF WITH (NOLOCK) 
	  
      GROUP BY UAF.UserID            
    ) UserActiveFrom ON UserActiveFrom.UserID = UM.UserID            
      --LEFT JOIN UserReportAuthority UREA WITH (NOLOCK) ON UREA.UserID = UM.UserID      
      --LEFT JOIN UserMaster TLUM WITH (NOLOCK) ON TLUM.UserID = UREA.ParentUserID         
      LEFT JOIN RoleMAster userRoles WITH(NOLOCK) ON userRoles.RoleID=UM.RoleID                    
      INNER JOIN LocationMaster LM WITH(NOLOCK) ON LM.LocationID = UM.LocationID      
      INNER JOIN (  
       SELECT userID, uct.CompanyID FROM UserCompanyTxn uct WITH(NOLOCK)      
         WHERE CompanyID=@CompanyID      
        GROUP BY userID,CompanyID  
      ) uct ON uct.UserID=um.UserID      
   WHERE ((@Active = 1 AND UM.IsActive = 1) OR (@Active = 0 AND 1 = 1))      
   AND UM.RoleID IN (8,35,36,13,14,28,12)  
   AND um.UserID != 1281
  
   SELECT  ASS.RequirementID ,  ASS.RequirementAssignDate, USR.*  
   INTO #ReqAssing  
      FROM requirementassigntxn ASS WITH(nolock)    
      INNER JOIN requirementmaster RM1 WITH(nolock)ON  ASS.requirementid = RM1.requirementid    
      LEFT JOIN #UserListWithGoal USR WITH(nolock) ON  USR.UserID = ASS.UserID  
      LEFT JOIN requirementstatustxn RST WITH(nolock) ON  ASS.RequirementID = RST.requirementid    
      WHERE RM1.companyid = @CompanyID    
   AND  isrequirementassignedactive = 1    
   AND  CAST(ASS.RequirementAssignDate as DATE) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)    
   AND  isprimary = 1    
   AND  RST.statusid <> 14  
      
  
   
  
  
  
;WITH Actions as (     
    SELECT MS.SelectionID, MS.ActionTakenByUserID , MS.RequirementID, MS.CandidateID, MS.ActionTaken , MS.ActionID as CurrentActionID,  
   MS.ActionTakenDate, USERLIST.*  
   FROM dbo.VW_Submission MS  
   INNER JOIN #UserListWithGoal USERLIST ON MS.ActionTakenByUserID = USERLIST.UserID  
   WHERE MS.CompanyID=@CompanyID     
   AND Ms.ActionID >= 3    
   AND CAST(MS.ActionTakenDate as date) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)   
   AND MS.SubmissionStatus = 2  
  
 UNION  
  
  SELECT MS.SelectionID, MS.SubmissionByUserID , MS.RequirementID, MS.CandidateID, 4 ActionTaken,  MS.ActionID as CurrentActionID,  
   MS.ActionTakenDate  , USERLIST.*  
   FROM dbo.VW_Shortlist MS  
   INNER JOIN #UserListWithGoal USERLIST ON MS.SubmissionByUserID = USERLIST.UserID  
   WHERE MS.CompanyID=@CompanyID     
    AND Ms.ActionID >= 4    
    AND CAST(MS.ActionTakenDate as date) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)   
       
  
 UNION     
  SELECT  MS.SelectionID, MS.SubmissionByUserID , MS.RequirementID, MS.CandidateID, 5 ActionTaken,   MS.ActionID as CurrentActionID,  
   MS.ActionTakenDate  , USERLIST.*  
  FROM VW_Interview MS WITH (NOLOCK)    
    INNER JOIN #UserListWithGoal USERLIST ON MS.SubmissionByUserID = USERLIST.UserID  
  WHERE  CAST(MS.ActionTakenDate as date) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate as date)    
   and ms.CompanyID = @CompanyID  
  
     UNION     
  SELECT  MS.SelectionID, MS.SubmissionByUserID , MS.RequirementID, MS.CandidateID, 6 ActionTaken,  6 as CurrentActionID,  
   MS.ActionTakenDate  , USERLIST.*  
  FROM [VW_OfferAccepted] MS WITH (NOLOCK)    
    INNER JOIN #UserListWithGoal USERLIST ON MS.SubmissionByUserID = USERLIST.UserID  
  WHERE  CAST(MS.ActionTakenDate as date) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate as date)    
   and ms.CompanyID = @CompanyID  
    
  
  
 UNION    
       
  
  SELECT  MS.SelectionID, MS.SubmissionByUserID , MS.RequirementID, MS.CandidateID, MS.ActionTaken, MS.ActionTaken as CurrentActionID,   
   MS.ActionTakenDate , USERLIST.*   
  FROM VW_Hired MS WITH (NOLOCK)    
     INNER JOIN #UserListWithGoal USERLIST ON MS.SubmissionByUserID = USERLIST.UserID  
  WHERE  CAST(MS.ActionTakenDate as date) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate as date)    
   AND MS.ActionTaken = 7    
   AND MS.HiringStatusID = 2  
   AND MS.CompanyID = @CompanyID  
)  
   
  
   
Select AC.UserID    
  ,AC.DisplayUserName     
  ,Client.ClientName    
  ,null RequirementAssignDate    
  ,null ReqAttended    
  ,TotalSubmissionGoals          
  ,TotalInterviewGoals         
  ,TotalHiresGoals        
  ,TotalGPGoal   
  ,AC.SelectionID    
  ,RM1.RequirementID    
  ,AC.CandidateID    
  ,AM.ActionID    
  ,CandidateName =isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '')       
  ,RM1.RequirementCode    
  ,JTM.JobTitleText      
  ,AM.ActionName    
  ,Cur.ActionName CurrentAction     
  ,AC.ActionTakenDate    
  ,AC.ActionTakenDate UserWorkedDate    
  ,club.ClubName  
  ,RM1.CompanyID  
  FROM  RequirementMaster RM1 WITH(nolock)   
      INNER JOIN Actions AC WITH(nolock) ON AC.requirementid = RM1.requirementid  
   INNER JOIN ClientMaster AS Client WITH (NOLOCK) ON Client.ClientID = RM1.ClientID    
   INNER JOIN JobTitleMaster AS JTM WITH (NOLOCK) ON JTM.JobTitleID = RM1.JobTitleID    
      LEFT JOIN CategoryMaster Cat WITH(NOLOCK) ON cat.CategoryID = RM1.CategoryID    
      LEFT JOIN ClubMaster club WITH(NOLOCK) ON club.ClubID = cat.ClubID   
  LEFT JOIN ActionMaster AM WITH (NOLOCK) ON AM.ActionID = AC.ActionTaken    
  LEFT JOIN ActionMaster Cur WITH (NOLOCK) ON Cur.ActionID = AC.CurrentActionID    
   INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID=AC.CandidateID    
   WHERE AC.Userid  != 1281
  
 UNION   
    
  
Select USR.UserID    
  ,USR.DisplayUserName     
  ,Client.ClientName    
  ,USR.RequirementAssignDate    
  ,ReqAttended = (  SELECT top 1 1  
                                 FROM requirementmaster rm WITH(nolock)    
                                  INNER JOIN requirementdates rd WITH (nolock) ON rd.requirementid=rm.requirementid    
                                  INNER JOIN requirementassigntxn rat WITH (nolock) ON  rat.requirementid=rm.requirementid    
                                  INNER JOIN dbo.selection AS s WITH (nolock) ON  s.requirementid=rm.requirementid AND s.requirementid=rat.requirementid    
                                  INNER JOIN dbo.singleselection ss WITH (nolock) ON  ss.selectionid = s.selectionid    
                                  INNER JOIN dbo.multipleselection AS ms WITH (nolock)  ON s.selectionid = ms.selectionid    
                                  INNER JOIN submissiontxn st WITH (nolock) ON  st.multipleselectionid = ms.multipleselectionid    
                                  INNER JOIN submissionmaster sm WITH (nolock) ON  sm.submissionid = st.submissionid    
                                  INNER JOIN [dbo].[SubmissionByUser] sbu WITH (nolock) ON  sm.submissionid = sbu.submissionid    
                                  INNER JOIN [dbo].[RequirementStatusTxn] rst WITH (nolock) ON rst.requirementid = rm.requirementid    
                              WHERE CAST(isnull(rd.createddate, rm.createddate) as date) BETWEEN CAST(@StartDate as date) 
															AND  CAST(@EndDate as date)  AND   
										rat.isrequirementassignedactive = 1    
                                 AND CAST(ms.actiontakendate as date) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate as date)    
                                 AND rat.isprimary=1    
                                 AND rat.userid = USR.userid    
                                 AND sbu.userid = USR.userid    
                                 AND sm.submissionstatus = 2    
                                 AND ms.actiontaken = 3    
                                 AND rst.statusid <> 14    
								 AND RM.requirementid = RM1.requirementid  
                                    )    
  ,TotalSubmissionGoals          
  ,TotalInterviewGoals         
  ,TotalHiresGoals        
  ,TotalGPGoal   
  ,null SelectionID    
  ,RM1.RequirementID    
  ,null CandidateID    
  ,null ActionID    
  ,null CandidateName     
  ,RM1.RequirementCode    
  ,JTM.JobTitleText      
  ,null ActionName    
  ,null CurrentAction     
  ,USR.RequirementAssignDate as ActionTakenDate    
  ,null UserWorkedDate    
  ,club.ClubName  
  ,RM1.CompanyID  
  FROM  RequirementMaster RM1 WITH(nolock)   
      INNER JOIN #ReqAssing USR WITH(nolock) ON USR.requirementid = RM1.requirementid  
   LEFT JOIN ClientMaster AS Client WITH (NOLOCK) ON Client.ClientID = RM1.ClientID    
   LEFT JOIN JobTitleMaster AS JTM WITH (NOLOCK) ON JTM.JobTitleID = RM1.JobTitleID    
      LEFT JOIN CategoryMaster Cat WITH(NOLOCK) ON cat.CategoryID = RM1.CategoryID    
      LEFT JOIN ClubMaster club WITH(NOLOCK) ON club.ClubID = cat.ClubID   
   WHERE USR.Userid != 1281
  
  
     
      
  SET NOCOUNT OFF    
 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO

