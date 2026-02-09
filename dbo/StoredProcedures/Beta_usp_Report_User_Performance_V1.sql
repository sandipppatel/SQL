CREATE PROCEDURE [Beta_usp_Report_User_Performance_V1]      
/*      
Author: Kruti Tur      
Created On : 26-09-2022      
Decription : Summary Report of TR Performance detials with multiple users. (FOR EXE: ONE USER (TR/TL) CAN SUBMITE A CANDIDATE ON SUBMISSION STAGE THEN THIS CANDIDATE IS MOVED ANY STAGES BY ANOTHER USER. BUT IN THIS REPORT THIS CANDIDATE IS CONSIDERED FOR 
  
    
SUBMITTED USER ONLY AFTER SUBMISSION STAGES.)      
Parameters : Exec Beta_usp_Report_User_Performance_v1   1, 20,1, '2021-01-01'  , '2021-12-31','1330,1302,1202',1,55      
      
History Changes :       
SRNo  Changed Date   Changed By    Description         
1   09/09/2022    Sandip Patel    Update the Decimal value for GP Percentages.     
2   07/06/2024    Srishti Gaur    Added check for StatusId CABID:10493    
3 09/10/2024   Srishti Gaur   CABID:10784  
DECLARE      
*/      
@PageNo    INT            = 1,      
@PageSize  INT            = 20,      
@Active    BIT            = 1,      
@StartDate DATETIME        = NULL, -- '2023-03-07',      
@EndDate   DATETIME        = NULL, -- '2023-03-07',      
@UserIDs   varchar(500)    = '', --'432,1441',       
@CompanyID TINYINT        = 1 ,      
@LogInUserID INT        = 0      
AS      
     BEGIN      
         BEGIN TRY      
             SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;      
             SET NOCOUNT ON;      
         
   if @UserIDs is null or  @UserIDs=''      
   begin       
    set @UserIDs = @LogInUserID      
   end       
      
   IF OBJECT_ID('tempdb..#Users') IS NOT NULL      
   BEGIN      
    DROP TABLE #Users      
   END      
      
   CREATE TABLE #Users(UserID int)      
      
   INSERT INTO   #Users(UserID)      
   SELECT DATA FROM [dbo].[Split]( @UserIDs,',')      
   Option(maxrecursion 0)      
      
      
      
      
   DECLARE @Inhouse INT =0      
   DECLARE @InHouseClientID INT=110      
        
   SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)       
    inner join UserPermission UM WITH(NOLOCK)      
     ON UM.PermissionID=P.PermissionID       
   WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID      
      
      
             IF @PageSize IS NULL      
                 BEGIN      
                     SET @PageSize = 10;      
                 END;      
                   
             DECLARE @firstRecord INT;      
             SET @firstRecord = (@pageNo - 1) * @pageSize;      
             IF @StartDate IS NULL      
                 BEGIN      
                     SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 365, GETDATE()));      
                 END;      
      
      
             IF @EndDate IS NULL      
                 BEGIN      
                     SET @EndDate = GETDATE();      
                 END      
       
          
            SET @StartDate = dateadd(d, datediff(d, 0, @StartDate), 0)         
         
   SET @EndDate=DATEADD(ms, 86399997,convert(varchar(12), @EndDate ,101))      
      
   IF OBJECT_ID('tempdb..#GPMTable') IS NOT NULL      
    BEGIN      
     DROP TABLE #GPMTable      
    END      
     IF OBJECT_ID('tempdb..#GPTable') IS NOT NULL      
   BEGIN      
    DROP TABLE #GPTable      
   END      
      IF OBJECT_ID('tempdb..#tblUsers') IS NOT NULL      
   BEGIN      
    DROP TABLE #tblUsers      
   END      
   ----ALTER TABLE #tblUsers       
      
   CREATE TABLE #tblUsers (UserID int,       
   ParentUserID int      
   )      
   DECLARE @tblUser TABLE      
   (UserID int,       
   ParentUserID int      
   )      
   ;WITH Selects AS (      
           
     SELECT d.userID,d.ParentUserID as ParentUserID      
     FROM    UserReportAuthority d  WITH(NOLOCK)    
     WHERE   d.UserID in (SELECT UserID FROM #Users)      
     UNION ALL      
     SELECT  t.UserID,  t.ParentUserID       
     FROM    UserReportAuthority t WITH(NOLOCK) INNER JOIN      
       Selects s ON t.ParentUserID = s.userID       
       --and       
       --((ISNULL(@UserIDs,@LogInUserID) IS  NULL AND t.CompanyID=0)       
       -- OR (ISNULL(@UserIDs,@LogInUserID) IS NOT NULL AND t.CompanyID=1))      
      
   )      
   INSERT INTO #tblUsers(UserID,ParentUserID)      
   SELECT  UserID,ISNULL(ParentUserID,UserID)      
   FROM Selects        
           
         
   ; with zz as (Select t.UserID,t.ParentUserID from #tblUsers t INNER JOIN UserMaster Um WITH(NOLOCK) ON UM.Userid  = t.UserID Where Um.IsActive = 1      
   UNION      
   Select t.UserID,t.ParentUserID from #tblUsers t INNER JOIN UserActiveTo Um WITH(NOLOCK) ON UM.Userid  = t.UserID       
   Where @Active = 0 AND Um.UserActiveToDate between @StartDate and @EndDate      
   )       
   INSERT INTO @tblUser(UserID,ParentUserID)     SElect  Userid, ParentUserId from zz      
         
      
   --Select * from   @tblUser      
   --Select * from   #Users      
           
   --user goal       
   DECLARE @Weeks table(Dates datetime,theDayName varchar(20),DayofWkNum int)      
   DECLARE @DateWiseGoals TABLE(UserID INT,SubmissionGoal decimal(18,8) ,HiresGoal decimal(18,8),InterviewGoal decimal(18,8),GPGoal decimal(18,8))      
   DECLARE @DateWiseGoalstmp TABLE(UserID INT,SubmissionGoal decimal(18,8) ,HiresGoal decimal(18,8),InterviewGoal decimal(18,8),GPGoal decimal(18,8), GoalStartDate DATETIME, GoalEndDate DATETIME)      
    Declare @vl decimal(5,2) = 0.00      
   Select @vl =   dbo.UDF_GetWorkDaysRemoveWeekend(@StartDate, @EndDate);      
      
     --Select *, CASE WHEN GoalDuration  = 3 THEN 20.00 WHEN GoalDuration  = 2 THEN (20.00/4.00)      
     -- WHEN GoalDuration  = 1 THEN 1.0 END Vl from userperformancegoals  where  userid = 1330 and      
     -- ((@EndDate between  GoalStartDate and GoalEndDate OR @StartDate  between  GoalStartDate and GoalEndDate)      
     --OR (GoalStartDate between @StartDate and @EndDate or GoalEndDate between @StartDate and @EndDate))      
      
      
    /*      
      
    ;with cte as (      
     Select *, CASE WHEN GoalDuration  = 3 THEN 20.00 WHEN GoalDuration  = 2 THEN (20.00/4.00)      
      WHEN GoalDuration  = 1 THEN 1.0 END Vl,      
      CASE WHEN GoalDuration  = 3 THEN        
      datediff(MONTH,      
          CASE WHEN @StartDate > GoalStartDate THEN @StartDate      
         WHEN   @StartDate < GoalStartDate  THEN GoalStartDate  END ,      
      
         CASE WHEN @EndDate > GoalEndDate THEN GoalEndDate      
         WHEN   @EndDate < GoalEndDate  THEN @EndDate  END )      
       WHEN GoalDuration  = 2 THEN       
       datediff(WEEK,      
          CASE WHEN @StartDate > GoalStartDate THEN @StartDate      
         WHEN   @StartDate < GoalStartDate  THEN GoalStartDate  END ,      
      
         CASE WHEN @EndDate > GoalEndDate THEN GoalEndDate      
         WHEN   @EndDate < GoalEndDate  THEN @EndDate  END )      
      WHEN GoalDuration  = 1 THEN       
      datediff(DAY,      
          CASE WHEN @StartDate > GoalStartDate THEN @StartDate      
         WHEN   @StartDate < GoalStartDate  THEN GoalStartDate  END ,      
      
         CASE WHEN @EndDate > GoalEndDate THEN GoalEndDate      
         WHEN   @EndDate < GoalEndDate  THEN @EndDate  END ) END Duration      
       from userperformancegoals  where       
      ((@EndDate between  GoalStartDate and GoalEndDate OR @StartDate  between  GoalStartDate and GoalEndDate)      
     OR (GoalStartDate between @StartDate and @EndDate or GoalEndDate between @StartDate and @EndDate))      
     AND EXISTS (Select 1  from #tblUsers t where t.Userid  = userperformancegoals.Userid )      
             
     ), cte1 as (      
     Select  UserID , GoalStartDate, GoalEndDate ,      
       (SubmissionGoal / vl) as SubmissionGoal,       
       (InterviewGoal / vl) as InterviewGoal,       
       (StartGoal / vl) as StartGoal,       
       (GPGoal / vl) as GPGoal      
      FROM cte      
      )      
      INSERT INTO @DateWiseGoalstmp(UserID,SubmissionGoal,InterviewGoal,HiresGoal,GPGoal, GoalStartDate, GoalEndDate)      
      Select  UserID ,      
      sum(SubmissionGoal) / Count(SubmissionGoal) as SubmissionGoal,      
      sum(InterviewGoal) / Count(InterviewGoal) as InterviewGoal,      
      sum(StartGoal)  / Count(StartGoal)as StartGoal,      
      sum(GPGoal) / Count(GPGoal) as GPGoal, MIN(GoalStartDate) GoalStartDate, MAX(GoalEndDate) GoalEndDate      
       FROM cte1       
       Group by Userid       
      order by UserID      
      
            
      
              DECLARE @NumberOfDays INT= 0, @Dif int =1   , @DateDurationType varchar(15) = '';      
      
     Declare   @vl decimal(5,2)  = 0.00      
     Select @vl =   dbo.UDF_GetWorkDaysRemoveWeekend(@StartDate, @EndDate);      
      
     --IF @vl >= 22      
     --BEGIN      
     -- --Select 'Month'      
     -- DECLARE @SDT DATETIME = NULL      
     -- Select  top 1       
     --    @SDT =  CASE WHEN @StartDate > GoalStartDate THEN @StartDate      
     --    WHEN   @StartDate < GoalStartDate  THEN GoalStartDate  END       
     --    from userperformancegoals  where       
     --   ((@EndDate between  GoalStartDate and GoalEndDate OR @StartDate  between  GoalStartDate and GoalEndDate)      
     --  OR (GoalStartDate between @StartDate and @EndDate or GoalEndDate between @StartDate and @EndDate))      
     --  AND EXISTS (Select 1  from #tblUsers t where t.Userid  = userperformancegoals.Userid )      
     --  Order by GoalStartDate asc      
      
     -- Select @Dif =  (datediff(month, @StartDate, @EndDate)  +1)      
     -- SET @NumberOfDays = 20  *  @Dif      
     --END      
     --ELSE      
     --BEGIN      
     -- --Select 'Day'      
     -- SET @NumberOfDays =(( @vl/20.00) * 20.00)      
     -- IF  @NumberOfDays >= 21      
     -- BEGIN      
     --  SET @NumberOfDays = 20      
     -- END      
     --END      
     --Select @NumberOfDays  as [days]      
     INSERT INTO @DateWiseGoals(UserID,SubmissionGoal,InterviewGoal,HiresGoal,GPGoal)      
     select UserID,  CAST(SubmissionGoal AS decimal(18,8)) *  [dbo].[udf_GetGoalDays]( @vl, GoalStartDate,@StartDate, @EndDate)    as SubmissionGoal ,        
        CAST(InterviewGoal AS decimal(18,8)) *    [dbo].[udf_GetGoalDays]( @vl, GoalStartDate,@StartDate, @EndDate)     as InterviewGoal,      
        CAST(HiresGoal AS decimal(18,8)) *    [dbo].[udf_GetGoalDays]( @vl, GoalStartDate,@StartDate, @EndDate)     as HiresGoal,      
        CAST(GPGoal AS decimal(18,8)) *    [dbo].[udf_GetGoalDays]( @vl, GoalStartDate,@StartDate, @EndDate)     as GPGoal  ---- , SubmissionGoal as vl , @NumberOfDays as dy,      
     from @DateWiseGoalstmp        
                
      
         */      
      
      
    ------------------------- New Logic      
                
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
     AND EXISTS (Select 1  from #tblUsers t where t.Userid  = userperformancegoals.Userid )         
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
      
      
--select * from @DateWiseGoalstmp where UserID = 1218         
--select * from @DateWiseGoals where UserID = 1218      
      
      
      
   --declare @DefaultGoal INT=1      
         
      
   --DECLARE @datediff INT=DATEDIFF(DAY,@startDate,@EndDate)      
   --DECLARE @Month INT=0      
   --IF(@datediff>=28)      
   -- BEGIN      
   --  SELECT @Month=DateDiff(Month, @startDate, dateadd(day,1,EOMONTH(@EndDate)))      
   -- END      
         
   --;WITH ctedaterange AS      
   --    (SELECT @StartDate as dates      
   --    ,DATEpart(dw,CAST(@StartDate as  DATE)) as DayofWkNum      
   --    ,DATENAME(dw,@StartDate) as theDayName      
   --     UNION ALL      
   --     SELECT  DATEADD(day, 1, dates)      
   --     ,DATEpart(dw,CAST(DATEADD(day, 1, dates) as  DATE)) as DayofWkNum      
   --     ,DATENAME(dw,DATEADD(day, 1, dates)) as theDayName      
   --   FROM ctedaterange      
   --      WHERE DATEADD(day, 1, dates) <= @EndDate      
   --    )      
   --   INSERT INTO @Weeks(Dates,theDayName,DayofWkNum)      
   --  SELECT [dates],theDayName,DayofWkNum                    
   --  FROM   ctedaterange where DayofWkNum not in (1,7)      
   --  OPTION (maxrecursion 0)      
      
   --IF(@Month>0)      
   -- BEGIN      
   --  INSERT INTO @DateWiseGoals(UserID,SubmissionGoal,InterviewGoal,HiresGoal,GPGoal)      
   --  SELECT up.UserID      
      
   --  ,TotalSubmissionGoals= (SubmissionGoal)*@Month      
   --  ,TotalInterviewGoals=(InterviewGoal)*@Month      
   --  ,TotalHiresGoals=(StartGoal)*@Month      
   --  ,TotalGPGoal=(GPGoal)*@Month      
   --   from userperformancegoals up WITH(NOLOCK)          
   --   where CAST(up.GoalStartDate as date) <= CAST(@Startdate as date) AND CAST(up.GoalEndDate as DATE) >= CAST(@EndDate as date)      
   -- END      
   --ELSE      
   -- BEGIN      
   --  INSERT INTO @DateWiseGoals(UserID,SubmissionGoal,InterviewGoal,HiresGoal,GPGoal)      
   --  SELECT up.UserID      
   --  ,TotalSubmissionGoals=CASE WHEN SUM(SubmissionGoal)<=1 THEN @DefaultGoal ELSE SUM(SubmissionGoal) END       
   --  ,TotalInterviewGoals=CASE WHEN SUM(InterviewGoal)<=1 THEN @DefaultGoal ELSE SUM(InterviewGoal) END      
   --  ,TotalHiresGoals=CASE WHEN SUM(HiresGoal)<=1 THEN @DefaultGoal ELSE SUM(HiresGoal) END       
   --  ,TotalGPGoal=CASE WHEN SUM(GPGoal)<=1 THEN @DefaultGoal ELSE SUM(GPGoal)  END      
   --   FROM @Weeks      
   --  INNER JOIN Beta_vw_User_Goals up WITH(NOLOCK)          
   --   ON Dates between up.GoalStartDate AND up.GoalEndDate           
   --  GROUP BY USERID          
   -- END      
         
      
         
          
   --end of the user goal      
      
      
      
    --Calculate GP  -- 28/7/2020 - Sweta Rana      
   -- ;WITH tmpuser as (      
   --SELECT um.UserID,um.DisplayUserName, case when  um.RoleID=14 then um.userID else  parentUser.UserID end as ParentUserID      
   --,case when  um.RoleID=14 then um.DisplayUserName else  parentUser.DisplayUserName end  as ParentUser       
   --FROM UserMaster UM WITH(NOLOCK)      
   --INNER JOIN UserRoles UR WITH(NOLOCK)      
   -- ON ur.UserID=UM.UserID       
         
   --INNER JOIN UserReportAuthority ReportTo WITH(NOLOCK)      
   -- ON ReportTo.UserID=UM.UserID      
   --inner join UserMaster parentUser WITH(NOLOCK)      
   -- on parentUser.UserID=ReportTo.ParentUserID      
   --WHERE UR.RoleID IN(14) and um.userID in  (SELECT UserID FROM #Users)      
   --UNION ALL       
   --SELECT TR.UserID,TR.DisplayUserName,ReportTo.ParentUserID,parentUser.DisplayUserName as ParentUser  FROM UserMaster TR WITH(NOLOCK)      
   ----INNER JOIN UserRoles TRUR WITH(NOLOCK)      
   ---- ON TRUR.UserID=TR.UserID       
   --INNER JOIN UserReportAuthority ReportTo WITH(NOLOCK)      
   -- ON ReportTo.UserID=TR.UserID      
   --inner join UserMaster parentUser WITH(NOLOCK)      
   -- on parentUser.UserID=ReportTo.ParentUserID      
   --WHERE TR.RoleID IN(8,34,35,13)--ATL Role is under Team Lead      
   -- --AND TR.IsActive=1      
   -- AND ReportTo.ParentUserID IN( SELECT um.UserID FROM UserMaster UM WITH(NOLOCK)      
   --  INNER JOIN UserRoles UR WITH(NOLOCK)      
   --   ON ur.UserID=UM.UserID      
   -- AND TR.UserID NOT IN(      
   --  SELECT um.UserID FROM UserMaster UM WITH(NOLOCK)      
   --  INNER JOIN UserRoles UR WITH(NOLOCK)      
   --   ON ur.UserID=UM.UserID       
   --  WHERE UR.RoleID IN(14)      
   -- )       
   -- --WHERE UM.IsActive=1      
   -- )      
   --)      
        
   SELECT submissionUser.UserID      
    ,rm.RequirementID       
    ,users.ParentUserID      
    ,e.BillRate      
    ,e.PayRate      
    ,e.EmploymentStartDate      
    ,EmploymentEndDate = ISNULL(enddate.EEDate,om.OfferAcceptedEndDate)       
    ,CASE WHEN e.PayRateTypeID=5 THEN e.BillRate/1896       
    WHEN e.PayRateTypeID=4 THEN  e.BillRate/158      
    WHEN  e.PayRateTypeID=3 THEN  e.BillRate/79      
    WHEN  e.PayRateTypeID=2 THEN  e.BillRate/39.50      
    ELSE E.BillRate      
    END as NewBillRate      
    ,CASE WHEN e.PayRateTypeID=5 THEN e.PayRate/1896       
    WHEN e.PayRateTypeID=4 THEN  e.PayRate/158      
    WHEN  e.PayRateTypeID=3 THEN  e.PayRate/79      
    WHEN  e.PayRateTypeID=2 THEN  e.PayRate/39.50      
    ELSE E.PayRate      
    END as NewPayRate      
    ,TotalClientDisc=ISNULL(cd.TotalClientDisc,0.0239)      
    ,PayRateFees=CASE WHEN CTM.ContractTypeID=2 THEN 1 ELSE 1.17 END       
         
   --,(Convert(decimal(8,2),(isnull(RR.BillRateFromClient, 0) - isnull(RR.PayRateToCandidate, 0)) / Case WHEN CAST(RR.PayRateToCandidate AS decimal(8,2)) = 0.00 Then 1 ELSE isnull(RR.PayRateToCandidate, 1) END)) * 100  AS MarkUp      
   INTO #GPMTable       
   FROM SingleSelection ss WITH (NOLOCK)      
   INNER JOIN MultipleSelection ms WITH (NOLOCK)        
    ON ms.SelectionID = ss.SelectionID      
   INNER JOIN OfferAcceptedTXN oat WITH (NOLOCK)        
    ON oat.MultipleSelectionID = ms.MultipleSelectionID      
   INNER JOIN OfferAcceptedMaster om WITH (NOLOCK)        
    ON om.OfferAcceptedID = oat.OfferAcceptedID      
   INNER JOIN ContractTypeMaster CTM WITH (NOLOCK)        
    ON CTM.ContractTypeID= om.ContractTypeID      
   LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK)       
    ON EOAT.OfferAcceptedTXNID = oat.OfferAcceptedTXNID      
   LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK)       
    ON EPSD.EmploymentOATXNID = EOAT.EmploymentOATXNID      
   LEFT JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK)       
    ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID         
   INNER JOIN Employment E WITH(NOLOCK)       
    ON E.EmploymentOATXNID = EOAT.EmploymentOATXNID      
   INNER JOIN Selection s WITH (NOLOCK)        
    ON ss.SelectionID = s.SelectionID      
   INNER JOIN RequirementMaster rm WITH (NOLOCK)        
    ON rm.RequirementID = s.RequirementID      
   INNER JOIN Candidatemaster cm WITH (NOLOCK)        
    ON cm.CandidateID = s.CandidateID      
   INNER JOIN (      
    SELECT um.UserID      
     ,um.DisplayUserName      
     ,SelectionID      
    FROM MultipleSelection ms WITH (NOLOCK)      
    INNER JOIN UserMaster UM WITH (NOLOCK) ON ms.UserID = um.UserID ---------and RoleID in (8,14)  Commented by Sandip, It is not required for getting User on submission.      
    WHERE ms.ActionTaken = 3       
    ) submissionUser  ON submissionUser.SelectionID = s.SelectionID      
   INNER JOIN RequirementUserTxn rut  WITH (NOLOCK)       
    ON rut.RequirementID = rm.RequirementID      
   INNER JOIN ClientMaster clm WITH (NOLOCK)        
    ON clm.ClientID = rm.ClientID      
   INNER JOIN JobTitleMaster jtm WITH (NOLOCK)        
    ON jtm.JobTitleID = rm.JobTitleID      
   INNER JOIN @tblUser users on users.UserID=submissionUser.UserID      
   LEFT JOIN (      
    SELECT ClientID      
     ,Sum(CASE       
       WHEN DiscountPercentage >= 1      
        THEN DiscountPercentage / 100      
       ELSE DiscountPercentage      
       END) AS TotalClientDisc      
    FROM ClientDiscount  CD WITH (NOLOCK)       
    WHERE CD.DiscountTypeID=4      
    GROUP BY ClientID      
    ) cd ON cd.ClientID = rm.ClientID      
   LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK)       
    ON RR.RequirementID = RM.RequirementID      
   LEFT OUTER JOIN (      
     SELECT EmploymentOATXNID , EmploymentExpectedEndDate AS EEDate      
     FROM EmploymentEnd ED WITH(NOLOCK)       
  WHERE ModifiedDate = (SELECT Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)      
       WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID       
       GROUP BY ED1.EmploymentOATXNID)      
     ) enddate ON enddate.EmploymentOATXNID = EOAT.EmploymentOATXNID      
   WHERE       
    ((@Inhouse>0 AND 1=1)      
          OR( @Inhouse=0 AND       
         (RM.ClientID<>@InHouseClientID      
         OR (RM.RequirementID IN (      
         (select RequirementID FROM RequirementAssignTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)      
           union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID      
           union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)      
         ))))      
    AND ss.CompanyID=@CompanyID       
    AND ss.ActionID = 7 --Offer Accepted Stage      
    AND om.HiringStatusID=2--Hired      
    AND ISNULL(e.EmploymentStartDate,OM.OfferAcceptedStartDate) >= @StartDate      
    AND ISNULL(e.EmploymentStartDate,OM.OfferAcceptedStartDate) < dateadd(day, 1, @EndDate)      
    AND OM.OfferAcceptedStartDate <= GETDATE()      
    AND ((EPSM.EmploymentProjectStatusMasterID IN (6,8) AND datediff(DD, OM.OfferAcceptedStartDate, OM.OfferAcceptedEndDate) >= 30) --For Terminate/resignation should complete 30 days       
     OR (EPSM.EmploymentProjectStatusMasterID NOT IN (6,8) OR EPSM.EmploymentProjectStatusMasterID IS NULL ))      
      
   --Select * from #GPMTable      
      
    SELECT UserID,      
    GrossProfit = SUM(( CONVERT(DECIMAL(10,2),  dbo.ApplyMarkupOnRate(RequirementID,NewBillRate)-(NewPayRate * PayRateFees))))      
    INTO #GPTable      
    FROM #GPMTable      
    WHERE (  UserID in  (SELECT UserID FROM @tblUser)      
      )      
   GROUP BY UserID      
      
      
   --Select * from #GPMTable      
      
                 
             DECLARE @DaysDiff INT= 0;      
             SET @DaysDiff = DATEDIFF(DAY, @StartDate, @EndDate);      
                   
   ;WITH Recs as (      
    SELECT DISTINCT um.UserID,      
                    um.DisplayUserName,      
                    Submission = submission.Counts,    
     RequestedReview = Requestedreview.Counts,   --CABID:10784  
                    SubmissionComment = SubmissionComment.Counts,      
                    Shortlisted = Shortlisted.Counts,      
                    Interview = Interview.Counts,      
                    Hires = Placement.Counts,      
                    Calls = Calls.Counts,      
     VoiceCalls=VoiceCalls.Counts,      
                    Emails = Emails.Counts,      
                   -- AssignRequirement = AssignReq.Counts,      
                    ActualRequirementAssign = ReqAssign.Counts   ,       
                    --GOAL -- Updated -- 23-6-2020-Sweta Rana      
    --uPDATED  ON : 27-7-2020      
    SubmissionGoal = cast(UserGoal.TotalSubmissionGoals as decimal(18,2)) ,      
       InterviewGoal = cast(UserGoal.TotalInterviewGoals as decimal(18,2)),      
       HiresGoal= cast (UserGoal.TotalHiresGoals as decimal(18,2)),      
    SubmissionTargetAchieved= CASE WHEN submission.Counts IS NULL OR Submission.Counts <=0 THEN       
      0       
     ELSE       
      convert(decimal(9,2),(CAST( submission.counts AS decimal(18,8))/(CASE WHEN UserGoal.TotalSubmissionGoals<=0 THEN 1.0 else CAST(UserGoal.TotalSubmissionGoals as decimal(18,8)) END )*100)) -- changed by sweta divide by zero error encoured      
     END,                    
    InterviewTargetAchieved= CASE WHEN Interview.Counts IS NULL OR Interview.Counts <=0 THEN        
      0       
     ELSE           
      convert(decimal(9,2),(CAST( Interview.counts AS decimal(18,8))/ (CASE WHEN UserGoal.TotalInterviewGoals<=0 THEN 1.0 else CAST(UserGoal.TotalInterviewGoals as decimal(18,8)) END )*100)) -- changed by sweta divide by zero error encoured      
     END,                                           
    HiresTargetAchieved=CASE WHEN Placement.Counts IS NULL OR Placement.Counts <=0 THEN 0       
    ELSE       
 convert(decimal(9,2),(CAST( Placement.counts AS decimal(18,8))/(CASE WHEN UserGoal.TotalHiresGoals<=0 THEN 1.0 else CAST(UserGoal.TotalHiresGoals as decimal(18,8)) END )*100)) -- changed by sweta divide by zero error encoured      
    END,                                           
    GrossProfitGoal= convert(decimal(9,2), ISNULL(UserGoal.TotalGPGoal,0)),          
    GrossProfit = convert(decimal(9,2),ISNULL(GP.GrossProfit,0))      
    ,GrossProfitTargetAchieved = CASE WHEN GrossProfit IS NULL OR GrossProfit <=0 THEN 0 ELSE       
     convert(decimal(9,2),(CAST( GrossProfit AS decimal(9,2))/(CASE WHEN UserGoal.TotalGPGoal<=0 THEN 1.0 else CAST(UserGoal.TotalGPGoal as decimal(9,2)) END )*100)) -- changed by sweta divide by zero error encoured      
    END,      
   DateOfJoining = UserActiveFromDate,      
            LM.LocationName,      
            TeamLead = ParentreportingUser.DisplayUserName,      
   COUNT(0) OVER() AS TotalCount,      
   UserAttendance=CASE WHEN @DaysDiff=0 THEN  CASE WHEN EXISTS (SELECT 1 FROM UserAttendance Where UserID=UM.UserID AND CAST(InTime as date) = CAST(@StartDate as Date)) THEN 1 ELSE 0 END ELSE 0 END,      
   DaysDiff=@DaysDiff      
   ,UserRole=userRoles.RoleName      
   ,ParentRole=parentRoles.RoleName      
   ,RequirementsAttended = (      
   SELECT Count(DISTINCT RM.RequirementID)        
             
          FROM RequirementMaster RM WITH(NOLOCK)        
          INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID=RM.RequirementID      
          INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.RequirementID=RM.RequirementID      
          INNER JOIN dbo.Selection AS S WITH (NOLOCK) ON s.RequirementID=RM.RequirementID and s.RequirementID=RAT.RequirementID      
             INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID      
             INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID      
          INNER JOIN SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID      
          INNER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID      
          INNER JOIN [dbo].[SubmissionByUser] SBU WITH (NOLOCK) ON SM.SubmissionID = SBU.SubmissionID      
          INNER JOIN [dbo].[RequirementStatusTxn] RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID      
    
                       
         WHERE ISNULL(RD.CreatedDate, RM.CreatedDate) BETWEEN @StartDate AND @EndDate      
            AND RAT.IsRequirementAssignedActive = 1      
            AND MS.Actiontakendate BETWEEN @StartDate AND @EndDate      
            AND RAT.IsPrimary=1      
            AND RAT.UserID = UM.UserID      
            AND SBU.UserID = UM.UserID      
            AND SM.SubmissionStatus = 2      
            AND MS.ActionTaken = 3 -- 10 May 2022 Request from bhavin    
   AND RST.StatusID <> 14)  -- CABID:10493    
   ,OfferScore=ISNULL(Offer.Counts,0) --- 10 May 2022 Request from bhavin      
         
   FROM UserMaster UM WITH (NOLOCK) --submisison      
     LEFT JOIN(      
     Select UserID      
      ,TotalSubmissionGoals=SubmissionGoal      
      ,TotalInterviewGoals=InterviewGoal      
      ,TotalHiresGoals=HiresGoal        
      ,TotalGPGoal=GPGoal        
     FROM @DateWiseGoals       
     )UserGoal On UserGoal.UserID=um.UserID      
                  LEFT JOIN(      
     SELECT COUNT(MS.SelectionID) AS Counts,      
                        MSAction.UserID      
     FROM MultipleSelection MS WITH (NOLOCK)      
                    INNER JOIN SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID      
                    INNER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID      
                    INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID      
                    INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3      
      AND MSAction.SelectionID = Ms.SelectionID      
                  INNER JOIN RequirementMaster RM WITH(NOLOCK)      
      ON rm.RequirementID=SS.RequirementID      
     WHERE ((@Inhouse>0 AND 1=1)      
         OR( @Inhouse=0 AND       
        (RM.ClientID<>@InHouseClientID      
        OR (RM.RequirementID IN (      
        (select RequirementID FROM RequirementAssignTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)      
          union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID      
          union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)      
        ))))      
     AND  Ms.CompanyID = @CompanyID      
                       AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate      
                       AND SM.SubmissionStatus = 2      
                       AND SS.CandidateID NOT IN      
      (      
       SELECT CandidateID      
       FROM CandidatePortal WITH (NOLOCK)      
       WHERE PortalNameID = 18      
      )      
      GROUP BY MSAction.UserID      
    )submission ON submission.UserID = um.UserID   
-----------------------------------------------------------------------------------------------------------  
-----------------------------------------------------------------------------------------------------------  
 LEFT JOIN(      
     Select UserID      
      ,TotalSubmissionGoals=SubmissionGoal      
      ,TotalInterviewGoals=InterviewGoal      
      ,TotalHiresGoals=HiresGoal        
      ,TotalGPGoal=GPGoal        
     FROM @DateWiseGoals       
     )UserGoals On UserGoal.UserID=um.UserID      
                  LEFT JOIN(      
    SELECT COUNT(MS.SelectionID) AS Counts,      
                        MS.UserID      
     FROM MultipleSelection MS WITH (NOLOCK)      
                    INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID        
                  INNER JOIN RequirementMaster RM WITH(NOLOCK)      
      ON rm.RequirementID=SS.RequirementID      
     WHERE MS.ActionTaken IN (3,8,10) AND  
  ((@Inhouse>0 AND 1=1)      
         OR( @Inhouse=0 AND       
        (RM.ClientID<>@InHouseClientID      
        OR (RM.RequirementID IN (      
        (select RequirementID FROM RequirementAssignTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)      
          union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID      
          union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)      
        ))))      
      AND Ms.CompanyID = 1      
                        AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate      
                        AND SS.CandidateID NOT IN      
      (      
       SELECT CandidateID      
       FROM CandidatePortal WITH (NOLOCK)      
       WHERE PortalNameID = 18      
      )      
      GROUP BY MS.UserID      
 )Requestedreview ON Requestedreview.UserID = um.UserID  --CABID:10784  
---------------------------------------------------------------------------------------------------------  
---------------------------------------------------------------------------------------------------------  
 --shortlisted      
                LEFT JOIN(      
                 SELECT COUNT(MS.SelectionID) AS Counts,      
                        MSAction.UserID      
                 FROM MultipleSelection MS WITH (NOLOCK)      
                      INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID      
                      INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3      
                                                 AND MSAction.SelectionID = Ms.SelectionID      
      INNER JOIN RequirementMaster RM WITH(NOLOCK)      
       ON rm.RequirementID=SS.RequirementID      
      
                 WHERE       
     ((@Inhouse>0 AND 1=1)      
         OR( @Inhouse=0 AND       
        (RM.ClientID<>@InHouseClientID      
        OR (RM.RequirementID IN (      
        (select RequirementID FROM RequirementAssignTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)      
          union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID      
          union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)      
        ))))      
     AND Ms.CompanyID = @CompanyID      
                       AND Ms.ActionTaken = 4      
                       AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate      
                       AND SS.CandidateID NOT IN      
                 (      
                     SELECT CandidateID      
                     FROM CandidatePortal WITH (NOLOCK)      
                     WHERE PortalNameID = 18      
                 )      
                 GROUP BY MSAction.UserID      
             ) Shortlisted ON Shortlisted.UserID = um.UserID ----Interview      
          
    LEFT JOIN(                       
                 SELECT COUNT(1) AS Counts,      
      SubmissionByUserID as UserID      
              FROM [dbo].[VW_Interview]  I      
                 WHERE       
     ((@Inhouse>0 AND 1=1)      
         OR( @Inhouse=0 AND       
        (ClientID<>@InHouseClientID      
        OR (RequirementID IN (      
        (select RequirementID FROM RequirementAssignTxn a WITH(NOLOCK) Where a.RequirementID = i.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)      
          union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = i.RequirementID and  a.TeamLead= @LogInUserID      
          union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = i.RequirementID and  a.AccountManager= @LogInUserID)      
        ))))      
     AND i.ActionTakenDate BETWEEN CAST(@StartDate as date) AND CAST(@EndDate as date)      
                             
                 GROUP BY SubmissionByUserID      
             ) Interview ON Interview.UserID = um.UserID ----Placement      
    LEFT JOIN(      
                 SELECT COUNT(S.SelectionID) AS Counts,      
                        MSAction.UserID      
                 FROM dbo.Selection AS S WITH (NOLOCK)      
                      INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID      
                      INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID      
                      INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3      
                                                                             AND MSAction.SelectionID = Ms.SelectionID      
                      INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID      
                      INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID      
                      LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID      
                      LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID      
                      LEFT OUTER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID      
                  INNER JOIN RequirementMaster RM WITH(NOLOCK)      
       ON rm.RequirementID=S.RequirementID      
      
                 WHERE       
     ((@Inhouse>0 AND 1=1)      
         OR( @Inhouse=0 AND       
        (RM.ClientID<>@InHouseClientID      
        OR (RM.RequirementID IN (      
        (select RequirementID FROM RequirementAssignTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)      
          union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID      
          union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)      
        ))))      
     AND  Ms.CompanyID = @CompanyID      
                       AND SS.ActionID = 7      
                       AND Ms.ActionTaken = 7      
                       AND OAM.HiringStatusID = 2      
                       AND CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN CAST(ISNULL(@StartDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE) AND CAST(ISNULL(@EndDate, ISNULL(E.EmploymentStartDate, 
 
     
oam.OfferAcceptedStartDate)) AS DATE)      
                       AND S.CandidateID NOT IN      
                 (      
                     SELECT CandidateID      
                     FROM CandidatePortal WITH (NOLOCK)      
                     WHERE PortalNameID = 18      
                 )      
                 GROUP BY MSAction.UserID      
             ) Placement ON Placement.UserID = um.UserID ----submission comment       
    LEFT JOIN(      
                 SELECT COUNT(S.SelectionID) AS Counts,      
                        MSAction.UserID      
                 FROM dbo.Selection AS S WITH (NOLOCK)      
                      INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID      
                      INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID      
                      INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3      
                                                                             AND MSAction.SelectionID = Ms.SelectionID      
                      INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID      
                      INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID      
                      LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID      
                      LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID      
                      LEFT OUTER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID      
                  INNER JOIN RequirementMaster RM WITH(NOLOCK)      
       ON rm.RequirementID=S.RequirementID      
      
                 WHERE       
     ((@Inhouse>0 AND 1=1)      
         OR( @Inhouse=0 AND       
        (RM.ClientID<>@InHouseClientID      
        OR (RM.RequirementID IN (      
        (select RequirementID FROM RequirementAssignTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)      
          union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID      
          union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)      
        ))))      
     AND  Ms.CompanyID = @CompanyID      
                       AND SS.ActionID = 7      
                       AND Ms.ActionTaken = 7      
                      AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate      
           
                       AND S.CandidateID NOT IN      
                 (      
                     SELECT CandidateID      
                     FROM CandidatePortal WITH (NOLOCK)      
                     WHERE PortalNameID = 18      
                 )      
                 GROUP BY MSAction.UserID      
             ) Offer ON Offer.UserID = um.UserID -- Offer -- 10 May 2022 Request from Bhavin      
                  LEFT JOIN      
             (      
                 SELECT COUNT(1) Counts,      
                        IDs.UserID      
                 FROM IntensityDetailSelection IDS WITH (NOLOCK)      
                 WHERE IDS.CompanyID = @CompanyID      
                       AND IDS.CommentDate BETWEEN @StartDate AND @EndDate      
                 GROUP BY IDs.UserID      
             ) Submissioncomment ON Submissioncomment.UserID = Um.UserID ----Calls      
                  LEFT JOIN      
             (      
                 SELECT COUNT(1) AS Counts,      
                        CCCT.UserID      
                 FROM CallConversation CC WITH (NOLOCK)      
                      INNER JOIN CandidateCallConversationTxn CCCT WITH (NOLOCK) ON CCCT.CallConversationID = CC.CallConversationID      
                  LEFT JOIN RequirementMaster RM WITH(NOLOCK)      
       ON rm.RequirementID=CCCT.RequirementID      
      
                 WHERE       
     ((@Inhouse>0 AND 1=1)      
         OR( @Inhouse=0 AND       
        (RM.ClientID<>@InHouseClientID      
        OR ISNULL(RM.RequirementID,0)=0      
        OR (RM.RequirementID IN (      
        (select RequirementID FROM RequirementAssignTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)      
          union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID      
          union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)      
        ))))      
     AND  CC.CompanyID = @CompanyID      
                       AND CandidateCallConversationDate BETWEEN @StartDate AND @EndDate      
                       AND  TemplateID NOT IN(12,19) --Otrher then Voice Message       
        AND CCCT.CandidateID NOT IN      
                 (      
                     SELECT CandidateID      
                     FROM CandidatePortal WITH (NOLOCK)      
                     WHERE PortalNameID = 18      
                 )      
                 GROUP BY CCCT.UserID      
             ) Calls ON Calls.UserID = Um.UserID --Email      
             LEFT JOIN      
    (      
                 SELECT COUNT(1) AS Counts,      
                        CCCT.UserID      
                 FROM CallConversation CC WITH (NOLOCK)      
                      INNER JOIN CandidateCallConversationTxn CCCT WITH (NOLOCK) ON CCCT.CallConversationID = CC.CallConversationID      
                 LEFT JOIN RequirementMaster RM WITH(NOLOCK)      
       ON rm.RequirementID=CCCT.RequirementID      
      
                 WHERE       
     ((@Inhouse>0 AND 1=1)      
         OR( @Inhouse=0 AND       
        (RM.ClientID<>@InHouseClientID      
        OR ISNULL(RM.RequirementID,0)=0      
        OR (RM.RequirementID IN (      
        (select RequirementID FROM RequirementAssignTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)      
          union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID      
          union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)      
        ))))      
     AND   CC.CompanyID = @CompanyID      
                       AND CandidateCallConversationDate BETWEEN @StartDate AND @EndDate      
        AND TemplateID IN(12,19) --Voice Message       
                       AND CCCT.CandidateID NOT IN      
                 (      
                     SELECT CandidateID      
                     FROM CandidatePortal WITH (NOLOCK)      
                     WHERE PortalNameID = 18      
                 )      
                 GROUP BY CCCT.UserID      
             ) VoiceCalls ON VoiceCalls.UserID = Um.UserID --Email      
      
    LEFT JOIN      
             (      
                 SELECT COUNT(1) AS Counts,      
                        ETC.UserID      
                 FROM EmailToCandidate etc WITH (NOLOCK)      
                      INNER JOIN EmailToCandidateTxn extx WITH (NOLOCK) ON extx.EmailToCandidateID = etc.EmailToCandidateID      
                 LEFT JOIN RequirementMaster RM WITH(NOLOCK)      
       ON rm.RequirementID=etc.RequirementID      
      
                 WHERE       
     ((@Inhouse>0 AND 1=1)      
         OR( @Inhouse=0 AND       
        (RM.ClientID<>@InHouseClientID      
        OR ISNULL(RM.RequirementID,0)=0      
        OR (RM.RequirementID IN (      
        (select RequirementID FROM RequirementAssignTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)      
          union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID      
          union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)      
        ))))      
     AND   etc.CompanyID = @CompanyID      
                       AND etc.RequirementID IS NOT NULL      
                       AND ETC.EmailSentDate BETWEEN @StartDate AND @EndDate      
                 GROUP BY ETC.UserID      
             ) Emails ON Emails.UserID = UM.UserID --Actual Requirement Assign      
      
                  LEFT JOIN      
             (SELECT COUNT(1) AS Counts,      
                        UserID       
    FROM RequirementAssignTxn        
     INNER JOIN RequirementMaster on RequirementAssignTxn.RequirementID = RequirementMaster.RequirementID     
     INNER JOIN RequirementStatusTxn WITH(NOLOCK) on RequirementStatusTxn.RequirementID = RequirementMaster.RequirementID      
     
    WHERE RequirementAssignTxn.CompanyID = 1 AND IsRequirementAssignedActive = 1      
     AND RequirementMaster.CreatedDate BETWEEN @StartDate AND @EndDate      
     AND IsPrimary = 1     
  AND RequirementStatusTxn.StatusID <> 14 -- CABID:10493    
    Group by UserID      
             ) ReqAssign ON ReqAssign.UserID = UM.UserID --Assign Requirement      
      
          
                  LEFT JOIN      
      (      
       SELECT MIN(UserActiveFromDate) UserActiveFromDate,      
        UAF.UserID      
       FROM UserActiveFrom UAF WITH (NOLOCK)      
       GROUP BY UAF.UserID      
      ) UserActiveFrom ON UserActiveFrom.UserID = UM.UserID      
                  INNER JOIN LocationMaster LM WITH (NOLOCK) ON LM.LocationID = UM.LocationID      
                  INNER JOIN      
      (      
       SELECT userID,      
        uct.CompanyID      
       FROM UserCompanyTxn uct WITH (NOLOCK)      
       WHERE CompanyID = @CompanyID      
       GROUP BY userID,      
          CompanyID      
      ) uct ON uct.UserID = um.UserID      
   INNER JOIN @tblUser URA ON URA.UserID = UM.UserID      
            INNER JOIN UserMaster TLUM WITH (NOLOCK) ON TLUM.UserID = URA.ParentUserID      
   LEFT JOIN UserReportAuthority reportingUser WITH (NOLOCK) ON reportingUser.UserID = UM.UserID      
   LEFT JOIN UserMaster ParentreportingUser WITH (NOLOCK) ON ParentreportingUser.UserID = reportingUser.ParentUserID      
   LEFT JOIN RoleMAster userRoles WITH(NOLOCK) ON userRoles.RoleID=UM.RoleID      
   LEFT JOIN RoleMAster parentRoles WITH(NOLOCK) ON parentRoles.RoleID=ParentreportingUser.RoleID      
      LEFT JOIN #GPTable GP ON GP.UserID=um.UserID      
             WHERE      
    UM.RoleID IN(2, 8, 35, 36, 13, 14, 28,12)      
    --AND (      
    --                (UM.UserID in (SELECT UserID FROM #Users)      
    --                    OR TLUM.UserID in (SELECT UserID FROM #Users))      
    --             )      
     )      
     Select *       
     ,RequirementResponseRate= Convert(Decimal(9,2), (((convert(decimal(9,2),(CAST( ISNULL(RequirementsAttended,0) AS decimal)))) ) * 100 ) / (convert(decimal(9,2),(CAST(ISNULL(ActualRequirementAssign,1) AS decimal))))) --- 10 May 2022 Request from bhavin
  
    
      
      from Recs      
             ORDER BY DisplayUserName       
             OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY      
      
      
             OPTION(RECOMPILE);      
      
      
     DROP Table #GPMTable      
     DROP Table #GPTable      
             --================================================      
             SET NOCOUNT OFF;      
         END TRY      
         BEGIN CATCH      
             EXEC uspErrorHandling;      
         END CATCH;      
     END;

GO

