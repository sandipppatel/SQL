  
CREATE PROCEDURE [Beta_usp_Incentive_Calc_Report_V5]  
--Author : Shailesh Desai  
--Update date : 16-01-2023  
--Description : Get Incentive Calc Report details...................  
--Parameters  : Exec [Beta_usp_Incentive_Calc_ReportUserData_V3]  1,4,2022,2022,'1451', 1341,1  
  
 --DECLARE  
 @Quarter INT= 1   
,@QuarterEnd INT= 4   
,@Year INT= 2022   
,@YearEnd INT=2022  
,@UserIDs VARCHAR(MAX) = NULL--'376,267' --INT = 0 1636,1851  
,@LoggedInUserID INT= 0 ----347  
,@CompanyID TINYINT = 1  
,@CountryID INT = 0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
    
  IF (@CountryID = 0)  
  BEGIN  
   SET @CountryID = NULL  
  END  
  
  if @UserIDs is null or  @UserIDs=''  
   begin   
    set @UserIDs = @LoggedInUserID  
   end  
  IF OBJECT_ID('tempdb..#Users') IS NOT NULL  
   BEGIN  
    DROP TABLE #Users  
   END  
  
   CREATE TABLE #Users(UserID int)  
  
   INSERT INTO   #Users(UserID)  
   SELECT DATA FROM [dbo].[Split]( @UserIDs,',')  
   Option(maxrecursion 0)  
    
        DECLARE @Today DATE, @MonthsBack INT;  
  SET @Today = GETDATE();  
        SET @MonthsBack = 3;  
  
  DECLARE @Inhouse INT =0  
   DECLARE @InhouserClientID INT=110  
    
   SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)   
    inner join UserPermission UM WITH(NOLOCK)  
     ON UM.PermissionID=P.PermissionID   
   WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LoggedInUserID  
  
  DECLARE @LoggedInRole int =0  
        --if start date or end date is not given get current quarter data   
        IF @Quarter IS NULL   
        BEGIN  
   SET @Quarter = DATEPART(QUARTER,GETDATE())  
        END  
        IF(@QuarterEnd IS NULL)  
        BEGIN  
   SET @QuarterEnd=NULL  
        END  
        IF @Year IS NULL  
        BEGIN  
   SET @Year = DATEPART(YEAR,GETDATE())  
        END  
        IF @YearEnd IS NULL  
        BEGIN  
   SET @YearEnd = DATEPART(YEAR,GETDATE())  
        END  
          
  IF OBJECT_ID('tempdb..#tblUserID')IS NOT NULL  
        BEGIN  
   DROP TABLE #tblUserID  
        END  
          
    
  DECLARE @StartDate DATETIME ,@EndDate   DATETIME  
  DECLARE @Weeks table(Dates datetime,theDayName varchar(20),DayofWkNum int)  
  DECLARE @DateWiseGoals TABLE(UserID INT,SubmissionGoal decimal(18,8) ,HiresGoal decimal(18,8),InterviewGoal decimal(18,8),GPGoal decimal(18,8))  
  DECLARE @DateWiseGoalstmp TABLE(UserID INT,SubmissionGoal decimal(18,8) ,HiresGoal decimal(18,8),InterviewGoal decimal(18,8),GPGoal decimal(18,8), GoalStartDate DATETIME, GoalEndDate DATETIME)  
  
  Declare @vl decimal(6,2) = 0.00  
    Declare @DefaultGoal INT=1         
           
    SELECT   
     @StartDate=DATEFROMPARTS(@Year,(@Quarter * 3)-2,1),       
     @EndDate=EOMONTH(DATEFROMPARTS(@YearEnd,@QuarterEnd * 3,1))  
       
     SET @StartDate = dateadd(d, datediff(d, 0, @StartDate), 0)     
     SET @EndDate=DATEADD(ms, 86399997,convert(varchar(12), @EndDate ,101))  
  
            SET @vl =   dbo.UDF_GetWorkDaysRemoveWeekend(@StartDate, @EndDate);  
   --SELECT @vl  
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
  
   CREATE TABLE #tblUsers (UserID int,   
   ParentUserID int  
   )  
   DECLARE @tblUser TABLE  
   (UserID int,   
   ParentUserID int  
   )  
   ;WITH Selects AS (  
       
     SELECT d.userID,d.UserID as ParentUserID  
     FROM    UserReportAuthority d  
     WHERE   d.UserID in (SELECT UserID FROM #Users)  
     --UNION ALL  
     --SELECT  t.UserID,  t.ParentUserID   
     --FROM    UserReportAuthority t INNER JOIN  
     --  Selects s ON t.ParentUserID = s.userID          
  
   )  
   INSERT INTO #tblUsers(UserID,ParentUserID)  
   SELECT  UserID,ISNULL(ParentUserID,UserID)  
   FROM Selects    
       
   --SELECT * FROM #tblUsers  
   INSERT INTO @tblUser(UserID,ParentUserID)  
   Select t.UserID,t.ParentUserID from #tblUsers t INNER JOIN UserMaster Um WITH(NOLOCK) ON UM.Userid  = t.UserID Where Um.IsActive = 1 AND UM.UserID in (SELECT UserID FROM #Users)  
   UNION ALL   
   Select t.UserID,t.ParentUserID from #tblUsers t INNER JOIN UserActiveTo Um WITH(NOLOCK) ON UM.Userid  = t.UserID   
   Where --@Active = 0 AND   
   Um.UserActiveToDate between @StartDate and @EndDate  
  
   --SELECT * FROM @tblUser  
  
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
    ,COUNTRY.CountryName AS Country  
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
   INNER JOIN CountryMaster COUNTRY WITH(NOLOCK) ON COUNTRY.CountryID = rm.CountryID  
   WHERE   
    ((@Inhouse>0 AND 1=1)  
          OR( @Inhouse=0 AND   
         (--RM.ClientID<>@InHouseClientID  
          (RM.RequirementID IN (  
         (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LoggedInUserID AND a.IsRequirementAssignedActive=1)  
           union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LoggedInUserID  
           union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LoggedInUserID)  
         ))))  
    AND ss.CompanyID=@CompanyID   
    AND ss.ActionID = 7 --Offer Accepted Stage  
    AND om.HiringStatusID=2--Hired  
    AND ISNULL(e.EmploymentStartDate,OM.OfferAcceptedStartDate) >= @StartDate  
    AND ISNULL(e.EmploymentStartDate,OM.OfferAcceptedStartDate) < dateadd(day, 1, @EndDate)  
    AND OM.OfferAcceptedStartDate <= GETDATE()  
    AND ((EPSM.EmploymentProjectStatusMasterID IN (6,8) AND datediff(DD, OM.OfferAcceptedStartDate, OM.OfferAcceptedEndDate) >= 30) --For Terminate/resignation should complete 30 days   
     OR (EPSM.EmploymentProjectStatusMasterID NOT IN (6,8) OR EPSM.EmploymentProjectStatusMasterID IS NULL ))  
    AND RM.CountryID = ISNULL(@CountryID, RM.CountryID)  
   --Select * from #GPMTable  
  
    SELECT UserID,  
    GrossProfit = SUM(( CONVERT(DECIMAL(10,2),  dbo.ApplyMarkupOnRate(RequirementID,NewBillRate)-(NewPayRate * PayRateFees))))  
    INTO #GPTable  
    FROM #GPMTable  
    WHERE (  ParentUserID in  (SELECT UserID FROM @tblUser)  
      )  
   GROUP BY UserID  
  
  
   --Select * from #GPTable  
  
             
             DECLARE @DaysDiff INT= 0;  
         SET @DaysDiff = DATEDIFF(DAY, @StartDate, @EndDate);  
               
   ;WITH Recs as (  
    SELECT DISTINCT um.UserID,  
                    um.DisplayUserName AS 'UserName',UM.Roleid,           
     GrossProfit = convert(decimal(9,2),ISNULL(GP.GrossProfit,0))  
     ,GrossProfitTargetAchieved = CASE WHEN GrossProfit IS NULL OR GrossProfit <=0 THEN 0 ELSE   
            CONVERT(decimal(9,2),(CAST( GrossProfit AS decimal(9,2))/(CASE WHEN UserGoal.TotalGPGoal<=0 THEN 1.0 else CAST(UserGoal.TotalGPGoal as decimal(9,2)) END )*100)) -- changed by sweta divide by zero error encoured  
    END,  
    Usergoal.TotalGPGoal,Count(1)Over() TotalCount  
   FROM UserMaster UM WITH (NOLOCK) --submisison  
   LEFT JOIN multipleselection MSAction WITH (NOLOCK) ON UM.userid=MSAction.userid --and MSAction.ActionTaken = 3  
   LEFT JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MSAction.SelectionID  
   LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=SS.RequirementID  
            LEFT JOIN OfferAcceptedTXN OATXN WITH (NOLOCK) ON OATXN.MultipleSelectionID = MSAction.MultipleSelectionID  
            LEFT JOIN OfferAcceptedMaster newoffer WITH (NOLOCK) ON newoffer.OfferAcceptedID = OATXN.OfferAcceptedID  
     LEFT JOIN(  
     Select UserID  
      ,TotalSubmissionGoals=SubmissionGoal  
      ,TotalInterviewGoals=InterviewGoal  
      ,TotalHiresGoals=HiresGoal    
      ,TotalGPGoal=GPGoal    
     FROM @DateWiseGoals   
     )UserGoal On UserGoal.UserID=um.UserID      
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
   INNER JOIN CountryMaster COUNTRY WITH(NOLOCK) ON COUNTRY.CountryID = rm.CountryID  
             WHERE  
    UM.RoleID IN(2, 8, 35, 36, 13, 14, 28,12)  
    AND RM.CountryID = ISNULL(@CountryID, RM.CountryID)  
    --AND (  
    --                (UM.UserID in (SELECT UserID FROM #Users)  
    --                    OR TLUM.UserID in (SELECT UserID FROM #Users))  
    --             )  
     )  
     SELECT UserID,UserName,RoleID,GrossProfit,GrossProfitTargetAchieved,CONVERT(DECIMAL(9,2),TotalGPGoal) AS TotalGPGoal ,TotalCount,  
     ProposedAmount=CASE WHEN CONVERT(decimal(9,2),(CAST( GrossProfit AS decimal(9,2))/(CASE WHEN TotalGPGoal<=0 THEN 1.0 else CAST(TotalGPGoal as decimal(9,2)) END )*100)) between 85 and 99.99 THEN TotalGPGoal * 180  
               WHEN CONVERT(decimal(9,2),(CAST( GrossProfit AS decimal(9,2))/(CASE WHEN TotalGPGoal<=0 THEN 1.0 else CAST(TotalGPGoal as decimal(9,2)) END )*100)) between 100 and 119.99 THEN TotalGPGoal * 250  
               WHEN CONVERT(decimal(9,2),(CAST( GrossProfit AS decimal(9,2))/(CASE WHEN TotalGPGoal<=0 THEN 1.0 else CAST(TotalGPGoal as decimal(9,2)) END )*100)) between 120 and 149 THEN TotalGPGoal * 350  
               WHEN CONVERT(decimal(9,2),(CAST( GrossProfit AS decimal(9,2))/(CASE WHEN TotalGPGoal<=0 THEN 1.0 else CAST(TotalGPGoal as decimal(9,2)) END )*100))>=150  THEN TotalGPGoal * 500  
         ELSE 0 END   
    FROM Recs  
             ORDER BY UserName   
             OPTION(RECOMPILE);  
  
  
     DROP Table #GPMTable  
     DROP Table #GPTable  
     SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
     END;

GO

