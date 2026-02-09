CREATE PROCEDURE [Beta_SC_usp_Report_User_Performance_Details]  

 
@Active BIT = 1  
,@StartDate DATETIME =   NULL ---'2017-06-05'  
,@EndDate DATETIME =  NULL --- '2017-06-10'  
 ,@UserIDs   varchar(500)    = ''
,@CompanyID TINYINT=0  
,@LogInUserID INT        = 0      
,@CountryID INT=0  
AS  
BEGIN  
 BEGIN TRY  
  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;  
  SET NOCOUNT ON;  
    
  IF (@CountryID = 0)  
   BEGIN  
    SET @CountryID = NULL  
   END  
  
     IF OBJECT_ID('tempdb..#Users') IS NOT NULL      
   BEGIN      
    DROP TABLE #Users      
   END      
      
   CREATE TABLE #Users(UserID int)      
      
   INSERT INTO   #Users(UserID)      
   SELECT DATA FROM [dbo].[Split]( @UserIDs,',')   
  DECLARE @Inhouse INT =0  
  DECLARE @InHouseClientID INT=110  
    
  SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)   
   inner join UserPermission UM WITH(NOLOCK)  
    ON UM.PermissionID=P.PermissionID   
  WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID  
  
       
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
  --   select * from #users
  SELECT um.UserID  
  ,um.DisplayUserName   
  ,TeamLead=TLUM.DisplayUserName   
  ,userwise.SelectionID  
  ,userwise.RequirementID  
  ,userwise.CandidateID  
  ,userwise.ActionID  
  ,CandidateName=isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '')   
  ,rm.RequirementCode  
  ,Client.ClientName  
  ,JTM.JobTitleText    
  ,PAM.ActionName  
  ,AM.ActionName as CurrentAction   
  ,MS.ActionTakenDate  
  ,userwise.ActionTakenDate as UserWorkedDate  
  ,COUNT(0) OVER () AS TotalCount  
  ,club.ClubName  
  ,COUNTRY.CountryName AS [Country]  
  FROM UserMaster UM WITH (NOLOCK)    
  --submisison  
  LEFT JOIN(  
   SELECT MS.SelectionID,MSAction.UserID,ss.RequirementID,ss.CandidateID,MS.ActionTaken  
   ,S.ActionID  
   ,MSAction.ActionTakenDate  
    FROM MultipleSelection MS WITH (NOLOCK)  
    INNER JOIN SingleSelection S WITH (NOLOCK)   
      ON S.SelectionID = MS.SelectionID  
    INNER JOIN SubmissionTXN ST WITH (NOLOCK)   
     ON ST.MultipleSelectionID = MS.MultipleSelectionID  
    INNER JOIN SubmissionMaster SM WITH (NOLOCK)   
     ON SM.SubmissionID = ST.SubmissionID  
    INNER JOIN Selection SS WITH (NOLOCK)   
     ON SS.SelectionID = MS.SelectionID  
    INNER JOIN multipleselection MSAction WITH(NOLOCK)   
     ON MSAction.ActionTaken=3 AND MSAction.SelectionID=Ms.SelectionID  
    WHERE MS.CompanyID=@CompanyID   
     AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate  
     AND SM.SubmissionStatus = 2       
   UNION   
    SELECT MS.SelectionID,MSAction.UserID,ss.RequirementID,ss.CandidateID,MS.ActionTaken,  
    S.ActionID,  
    MSAction.ActionTakenDate  
     FROM MultipleSelection MS WITH (NOLOCK)  
     INNER JOIN Selection SS WITH (NOLOCK)   
      ON SS.SelectionID = MS.SelectionID  
     INNER JOIN SingleSelection S WITH (NOLOCK)   
      ON S.SelectionID = MS.SelectionID  
     INNER JOIN multipleselection MSAction WITH(NOLOCK)   
      ON MSAction.ActionTaken=3 AND MSAction.SelectionID=Ms.SelectionID      
     WHERE MS.CompanyID=@CompanyID   
      AND Ms.ActionTaken = 4  
      AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate       
   UNION   
    SELECT  MS.SelectionID, MS.SubmissionByUserID UserID, MS.RequirementID, MS.CandidateID, MS.ActionTaken,  
    MS.ActionID,  
    MS.ActionTakenDate  
    FROM VW_Interview MS WITH (NOLOCK)  
    WHERE  MS.ActionTakenDate BETWEEN CAST(@StartDate as date) AND CAST(@EndDate as date)  
     AND SubmissionByUserID IN(SELECT UserID FROM #Users)   
   union  
    SELECT  S.SelectionID,MSAction.UserID,  
    ss.RequirementID,ss.CandidateID,ms.ActionTaken,  
    S.ActionID  
    ,MSAction.ActionTakenDate  
    FROM dbo.Selection AS sS WITH (NOLOCK)  
    INNER JOIN dbo.SingleSelection S WITH (NOLOCK)   
     ON SS.SelectionID = S.SelectionID  
    INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK)   
     ON S.SelectionID = MS.SelectionID  
    INNER JOIN multipleselection MSAction WITH(NOLOCK)   
     ON MSAction.ActionTaken=3 AND MSAction.SelectionID=Ms.SelectionID     
    INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK)   
     ON OAT.MultipleSelectionID = MS.MultipleSelectionID  
    INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK)   
     ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
    LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK)   
     ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID  
    LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK)   
     ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID  
    LEFT OUTER JOIN Employment E WITH(NOLOCK)   
     ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID  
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
   
  LEFT JOIN UserReportAuthority URA WITH (NOLOCK)   
   ON URA.UserID = UM.UserID  
  LEFT JOIN UserMaster TLUM WITH (NOLOCK)   
   ON TLUM.UserID = URA.ParentUserID  
  LEFT JOIN ActionMaster AM WITH (NOLOCK)   
   ON AM.ActionID=userwise.ActionID  
  LEFT JOIN ActionMaster PAM WITH (NOLOCK)   
   ON PAM.ActionID=userwise.ActionTaken  
  INNER JOIN RequirementMaster RM WITH (NOLOCK)   
   ON rm.RequirementID=userwise.RequirementID  
  INNER JOIN ClientMaster AS Client WITH (NOLOCK)   
   ON Client.ClientID = RM.ClientID  
  INNER JOIN JobTitleMaster AS JTM WITH (NOLOCK)   
   ON JTM.JobTitleID = RM.JobTitleID  
  INNER JOIN CandidateMaster CM WITH (NOLOCK)   
   ON CM.CandidateID=userwise.CandidateID  
  INNER JOIN MultipleSelection MS WITH (NOLOCK)   
   ON MS.SelectionID=userwise.SelectionID AND ms.ActionTaken=userwise.ActionID  
  LEFT JOIN CategoryMaster Cat WITH(NOLOCK)   
   ON cat.CategoryID=rm.CategoryID  
  LEFT JOIN ClubMaster club WITH(NOLOCK)   
   ON club.ClubID=cat.ClubID  
  INNER JOIN LocationMaster LM WITH(NOLOCK)   
   ON LM.LocationID = UM.LocationID  
  INNER JOIN (SELECT userID,uct.CompanyID FROM UserCompanyTxn uct WITH(NOLOCK)  
   WHERE CompanyID=@CompanyID  
   GROUP BY userID,CompanyID) uct ON uct.UserID=um.UserID  
  INNER JOIN CountryMaster COUNTRY WITH (NOLOCK)   
   ON COUNTRY.CountryID = rm.CountryID  
  WHERE   
  ((@Inhouse>0 AND 1=1)  
         OR( @Inhouse=0 AND   
        (RM.ClientID<>@InHouseClientID  
        OR (RM.RequirementID IN (  
        (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)  
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID  
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)  
        ))))  
   AND ((@Active = 1 AND UM.IsActive = 1) OR (@Active = 0 AND 1 = 1))  
   AND UM.RoleID IN(8,35,36,13,14,28,12)  
   AND ((UM.UserID IN (SELECT UserID FROM #Users) ) OR TLUM.UserID  IN (SELECT UserID FROM #Users)) 
  ---AND ((@UserIDs <> 0  AND (UM.UserID IN (SELECT UserID FROM #Users) ) OR TLUM.UserID  IN (SELECT UserID FROM #Users) ) )
   AND RM.CountryID = ISNULL(@CountryID, RM.CountryID)  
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

