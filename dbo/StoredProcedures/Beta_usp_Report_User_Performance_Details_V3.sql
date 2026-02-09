
CREATE PROCEDURE [dbo].[Beta_usp_Report_User_Performance_Details_V3]
----Author	: Sunil Jadhav
----Created On: 11-03-2025
----Decription: Summary Report of TR Performance detials. 
----Parameters: Exec Beta_usp_Report_User_Performance_Details_v3   1, 20,1, '2017-06-05 00:00:00'  , '2017-06-10 00:00:00', 308,0
--DECLARE    
@Active    BIT             = 1,      
@StartDate DATETIME        = NULL,--'2025-01-01', -- '2023-03-07',      
@EndDate   DATETIME        = NULL,--'2025-01-31', -- '2023-03-07',      
@UserIDs   varchar(500)    = NULL,--'2030', --'432,1441',       
@CompanyID TINYINT         = 1 ,      
@LogInUserID INT           = 55  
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
   INSERT INTO @tblUser(UserID,ParentUserID)     
   SElect  Userid, ParentUserId from zz      
        
      
   --Select * from   @tblUser      
   --Select * from   #Users      
   --SELECT * FROm #tblUsers        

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




		SELECT um.UserID
		,Client.ClientName
		,um.DisplayUserName
	    ,UserRoles=userRoles.RoleName
		,TeamLead=TLUM.DisplayUserName 		
		,UserActiveFrom.UserActiveFromDAte As DateOfJoining
		,LM.LocationName AS [Location]
		,CAST (ReqAssign.RequirementAssignDate AS DATE)RequirementAssignDate
		,ReqAttended.RequirementID as ReqAttended
		,TotalSubmissionGoals=CAST(DWG.SubmissionGoal AS NUMERIC(10,2))       
        ,TotalInterviewGoals=CAST(DWG.InterviewGoal AS NUMERIC(10,2))      
        ,TotalHiresGoals=CAST(DWG.HiresGoal AS NUMERIC(10,2))        
        ,TotalGPGoal=CAST(DWG.GPGoal AS NUMERIC(10,2))
		,GP.GrossProfit
		,userwise.SelectionID
		,userwise.RequirementID
		,rm.RequirementCode
		,userwise.CandidateID
		,userwise.ActionID
		,CandidateName=isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') 					
		,PAM.ActionName
		,AM.ActionName as CurrentAction 
		,MS.ActionTakenDate
		,userwise.ActionTakenDate as UserWorkedDate
		,COUNT(0) OVER () AS TotalCount
		,club.ClubName
		FROM UserMaster UM WITH (NOLOCK)  
		LEFT JOIN ( SELECT MIN(UserActiveFromDate) UserActiveFromDate, UAF.UserID      
                    FROM UserActiveFrom UAF WITH (NOLOCK)      
                    GROUP BY UAF.UserID      
            ) UserActiveFrom ON UserActiveFrom.UserID = UM.UserID 
		LEFT JOIN 	#GPTable GP ON GP.UserID=UM.UserID
       	--submisison
		LEFT JOIN(
			SELECT MS.SelectionID,MSAction.UserID,ss.RequirementID,ss.CandidateID,MS.ActionTaken
			,S.ActionID
			,MSAction.ActionTakenDate
				FROM MultipleSelection MS WITH (NOLOCK)
				INNER JOIN SingleSelection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
				INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
				INNER JOIN multipleselection MSAction WITH(NOLOCK) ON MSAction.ActionTaken=3 AND MSAction.SelectionID=Ms.SelectionID
				WHERE MS.CompanyID=@CompanyID 
					AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
					AND SM.SubmissionStatus = 2					
			UNION 
				SELECT MS.SelectionID,MSAction.UserID,ss.RequirementID,ss.CandidateID,MS.ActionTaken,
				S.ActionID,
				MSAction.ActionTakenDate
					FROM MultipleSelection MS WITH (NOLOCK)
					INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					INNER JOIN SingleSelection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN multipleselection MSAction WITH(NOLOCK) ON MSAction.ActionTaken=3 AND MSAction.SelectionID=Ms.SelectionID				
					WHERE MS.CompanyID=@CompanyID 
						AND Ms.ActionTaken = 4
						AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate					
			UNION 
				SELECT  MS.SelectionID, MS.SubmissionByUserID UserID, MS.RequirementID, MS.CandidateID, MS.ActionTaken,
				MS.ActionID,
				MS.ActionTakenDate
				FROM VW_Interview MS WITH (NOLOCK)
				WHERE  MS.ActionTakenDate BETWEEN CAST(@StartDate as date) AND CAST(@EndDate as date)
					AND SubmissionByUserID IN (SELECT USERID FROM @tblUser)
			union
				SELECT  S.SelectionID,MSAction.UserID,
				ss.RequirementID,ss.CandidateID,ms.ActionTaken,
				S.ActionID
				,MSAction.ActionTakenDate
				FROM dbo.Selection AS sS WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection S WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK)ON S.SelectionID = MS.SelectionID
				INNER JOIN multipleselection MSAction WITH(NOLOCK) ON MSAction.ActionTaken=3 AND MSAction.SelectionID=Ms.SelectionID			
				INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT OUTER JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				WHERE sS.CompanyID=@CompanyID 
					AND S.ActionID = 7
					AND Ms.ActionTaken = 7
					AND OAM.HiringStatusID = 2 						
					AND CAST( isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) AS DATE) 
					BETWEEN  CAST(ISNULL(@StartDate, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE)
					AND CAST(ISNULL(@EndDate, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE)
					AND SS.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)				
				) userwise ON userwise.UserID=um.UserID
		----submission comment 	
        LEFT JOIN @DateWiseGoals DWG ON DWG.UserID=userwise.UserID
		LEFT JOIN UserReportAuthority URA WITH (NOLOCK) ON URA.UserID = UM.UserID
		LEFT JOIN UserMaster TLUM WITH (NOLOCK) ON TLUM.UserID = URA.ParentUserID
        LEFT JOIN RoleMAster userRoles WITH(NOLOCK) ON userRoles.RoleID=TLUM.RoleID
		LEFT JOIN ActionMaster AM WITH (NOLOCK) ON AM.ActionID=userwise.ActionID
		LEFT JOIN ActionMaster PAM WITH (NOLOCK) ON PAM.ActionID=userwise.ActionTaken
		INNER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID=userwise.RequirementID
		INNER JOIN RequirementAssignTxn ReqAssign WITH (NOLOCK) ON ReqAssign.RequirementID=RM.RequirementID
		                              AND ReqAssign.CompanyID = 1 AND ReqAssign.IsRequirementAssignedActive = 1 
									  AND ReqAssign.IsPrimary = 1 								
		INNER JOIN RequirementStatusTxn WITH(NOLOCK) on RequirementStatusTxn.RequirementID = RM.RequirementID
		                                            AND RequirementStatusTxn.StatusID <> 14
       LEFT JOIN ((      
         SELECT DISTINCT RM.RequirementID                     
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
            AND RAT.UserID IN (SELECT USERID FROM @tblUser)       
            AND SBU.UserID IN (SELECT USERID FROM @tblUser)     
			--AND ((@UserID <> 0  AND (RAT.UserID = @UserID )) OR (@UserID = 0 AND 1 = 1))
			--AND ((@UserID <> 0  AND (SBU.UserID = @UserID )) OR (@UserID = 0 AND 1 = 1))
            AND SM.SubmissionStatus = 2      
            AND MS.ActionTaken = 3 -- 10 May 2022 Request from bhavin    
            AND RST.StatusID <> 14)
		) ReqAttended ON ReqAttended.RequirementID=RM.RequirementID
		INNER JOIN ClientMaster AS Client WITH (NOLOCK) ON Client.ClientID = RM.ClientID      		
		INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID=userwise.CandidateID
		INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID=userwise.SelectionID AND ms.ActionTaken=userwise.ActionID
		LEFT JOIN CategoryMaster Cat WITH(NOLOCK) ON cat.CategoryID=rm.CategoryID
		LEFT JOIN ClubMaster club WITH(NOLOCK) ON club.ClubID=cat.ClubID
		INNER JOIN LocationMaster LM WITH(NOLOCK) ON LM.LocationID = UM.LocationID
		INNER JOIN (SELECT userID,uct.CompanyID FROM UserCompanyTxn uct WITH(NOLOCK)
			WHERE CompanyID=@CompanyID
			GROUP BY userID,CompanyID) uct ON uct.UserID=um.UserID
		WHERE 
		((@Inhouse>0 AND 1=1)OR( @Inhouse=0 AND (RM.ClientID<>@InHouseClientID
		OR (RM.RequirementID IN ((select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
								union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
								union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
								))))
			AND ((@Active = 1 AND UM.IsActive = 1) OR (@Active = 0 AND 1 = 1))
			AND UM.RoleID IN(8,35,36,13,14,28,12)
			AND UM.UserID IN (SELECT USERID FROM @tblUser) 
	     ORDER BY PAM.ActionID ASC
		--FETCH NEXT @pageSize Rows ONLY
		--OPTION (RECOMPILE);

		--================================================
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

