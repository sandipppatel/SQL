CREATE PROCEDURE [dbo].[Beta_usp_Report_User_Performance_Emails_Details_V3]
--==========================================================================
----Author	: Sunil Jadhav
----Created On: 11-03-2025
----Decription: Summary Report of TR Performance Calls And Emails detials. 
----Parameters: Exec [Beta_usp_Report_User_Performance_Emails_Details_V3]   1, 20,1, '2017-06-05 00:00:00'  , '2017-06-10 00:00:00', 308,0
--==========================================================================
--DECLARE 
@Active BIT = 1
,@StartDate DATETIME   = NULL--'2025-01-01' ---'2017-06-05'
,@EndDate DATETIME     = NULL--'2025-01-31' --- '2017-06-10'
,@UserIDs VARCHAR(500) = NULL--'2030'
,@CompanyID	TINYINT    = 1
,@LogInUserID INT      = 0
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

	
DECLARE @EmailData TABLE (ID INT IDENTITY(1,1),EmailToCandidateID INT,EmailSentDate DATETIME,
EmailSubject VARCHAR (MAX),RequirementID INT,
RequirementCode VARCHAR (150),
CandidateID INT,CandidateName VARCHAR (250),
UserID INT)

INSERT INTO @EmailData (EmailToCandidateID,EmailSentDate,EmailSubject,RequirementID,RequirementCode,
CandidateID,CandidateName,UserID)

SELECT distinct ETC.EmailToCandidateID, 
				         CAST (ETC.EmailSentDate AS DATE),
						 ETC.EmailSubject,
						 ETC.RequirementID,
						 RM.RequirementCode,
						 EXTX.CandidateID,
						 CandidateName=isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') ,
                         ETC.UserID      
        FROM EmailToCandidate etc WITH (NOLOCK)      
          INNER JOIN EmailToCandidateTxn extx WITH (NOLOCK) ON extx.EmailToCandidateID = etc.EmailToCandidateID      
          LEFT JOIN RequirementMaster RM WITH(NOLOCK)ON rm.RequirementID=etc.RequirementID   
		  LEFT JOIN CandidateMaster CM WITH(NOLOCK)ON CM.CandidateID=EXTX.CandidateID 
        WHERE  ((@Inhouse>0 AND 1=1)      
         OR( @Inhouse=0 AND       
        (RM.ClientID<>@InHouseClientID      
        OR (RM.RequirementID IN (      
        (select RequirementID FROM RequirementAssignTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)      
          union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID      
          union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK) Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)      
        ))))      
     AND etc.CompanyID = @CompanyID      
                       AND etc.RequirementID IS NOT NULL      
                       AND ETC.EmailSentDate BETWEEN @StartDate AND @EndDate      
                   AND ETC.UserID IN (SELECT USERID FROM @tblUser) 
SELECT um.UserID
		,um.DisplayUserName ,		
		--ED.EmailToCandidateID, 
		ED.EmailSentDate,
		COUNT (ED.CandidateID) AS NumberOfEmailSentToCandidates,
		--ED.CandidateName AS CandidateName,		
		ED.RequirementID AS RequirementID,
		ED.RequirementCode AS RequirementCode
		FROM UserMaster UM WITH (NOLOCK)              
     INNER JOIN @EmailData ED  ON ED.UserID=UM.UserID 
    WHERE
			((@Active = 1 AND UM.IsActive = 1) OR (@Active = 0 AND 1 = 1))
			AND UM.RoleID IN(8,35,36,13,14,28,12)
			AND UM.UserID IN (SELECT USERID FROM @tblUser)
			GROUP BY ED.RequirementID,ED.RequirementCode,um.UserID
		,um.DisplayUserName ,		
		--ED.EmailToCandidateID, 
		ED.EmailSentDate


    		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

