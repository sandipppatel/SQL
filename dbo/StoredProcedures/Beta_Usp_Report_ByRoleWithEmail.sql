
CREATE PROCEDURE [dbo].[Beta_Usp_Report_ByRoleWithEmail] 

/*
Author		:	Shailesh Desai
Created ON.	:	31/DEC/2019
Description :	Summary Report By Role
				--updated singleselection actionid to multipleselect actiontaken
				--maintaining hirarachy for SA,TR,TL 				
Parameter	:	Exec [Beta_Usp_Report_ByRoleWithEmail]  @PageNo  = 1
	,@PageSize  = 20
	,@RoleID  = 8
	,@UserID  = 1054
	,@StartDate  = N'06/05/2016'
	,@EndDate  = N'06/12/2016'
*/

@PageNo         INT      = 1,
@PageSize       INT      = 10,
@UserID         INT      = 0,
@RoleID         INT      = 0,
@StartDate      DATETIME = NULL,
@EndDate        DATETIME = NULL,
@LoggedInUserID INT      = 0,
@CompanyID TINYINT		= 0

AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

			 --DECLARE @RoleID INT = 0
			DECLARE @Inhouse INT =0
			DECLARE @InHouseClientID INT=110
		
			SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
				inner join UserPermission UM WITH(NOLOCK)
					ON UM.PermissionID=P.PermissionID 
			WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LoggedInUserID

             IF @PageSize IS NULL
                 SET @PageSize = 10;
             DECLARE @firstRecord INT, @LoggedInRole INT= 0;
             DECLARE @tblUserID TABLE(UserID INT);
             SET @firstRecord = (@pageNo - 1) * @pageSize;
             IF(@UserID <> 0)
                 BEGIN
                     SELECT @RoleID = RoleID
                     FROM UserMaster UM
                     WHERE UM.UserID = @UserID;
                 END;
             ELSE
             IF(@LoggedInUserID <> 0)
                 BEGIN
                     SELECT @LoggedInRole = RoleID
                     FROM UserMaster WITH (NOLOCK)
                     WHERE UserID = @LoggedInUserID
                           AND RoleID NOT IN(1, 2, 5, 6, 7, 9, 17);
                     IF(@LoggedInRole <> 0)
                         BEGIN
                             WITH q
                                  AS(
                                  SELECT *
                                  FROM UserReportAuthority WITH (NOLOCK)
                                  WHERE ParentUserID = @LoggedInUserID -- this condition defines the ultimate ancestors in your chain, change it as appropriate
				
                                  UNION ALL
                                  SELECT m.*
                                  FROM UserReportAuthority m WITH (NOLOCK)
                                       JOIN q ON m.ParentUserID = q.UserID)
                                  INSERT INTO @tblUserID
                                         SELECT UserID
                                         FROM
                                         (
                                             SELECT q.UserID
                                             FROM q
                                                  INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = q.USERID
                                             WHERE um.IsActive = 1
                                             UNION
                                             SELECT @LoggedInUserID
                                         ) m;
                         END;
                 END;


             IF @EndDate IS NOT NULL
                 BEGIN
                     SET @EndDate = DATEADD(hour, 23, @EndDate);
                 END;
             IF(OBJECT_ID('tempdb..#DailyReport') IS NOT NULL)
                 BEGIN
                     DROP TABLE #DailyReport;
                 END;
             CREATE TABLE #DailyReport
             (RequirementID INT,
              UserID        INT,
              Submission    INT,
              Shortlisted   INT,
              Interview     INT,
              Hired         INT,
              Email         INT,
              Calls         INT,
              VM            INT --Voice Message
             --,MailBySA INT
             --,SubmissionBySA INT
             );
             IF(@RoleID IN(8,35,36) OR @LoggedInRole <> 0) ---- 8,35,36 = Recruiter Role
                 BEGIN	
				 		 
                     INSERT INTO #DailyReport
                            SELECT s.RequirementID,
                                   submision.UserID,
                                   SUM(CASE
                                           WHEN MS.ActionTaken = 3
                                           THEN 1
                                           ELSE 0
                                       END) AS Submission,
                                   SUM(CASE
                                           WHEN MS.ActionTaken = 4
                                           THEN 1
                                           ELSE 0
                                       END) AS Shortlisted,
                                   SUM(CASE
                                           WHEN MS.ActionTaken = 5
                                           THEN 1
                                           ELSE 0
                                       END) AS Interview,
                                   SUM(CASE
                                           WHEN MS.ActionTaken = 7
                                           THEN 1
                                           ELSE 0
                                       END) AS Hired,
                                   0 AS Email,
                                   0 AS Calls,
                                   0 AS VM
                            FROM
                            (
                                SELECT ms.SelectionID,
                                       um.UserID
                                FROM MultipleSelection ms WITH (NOLOCK)
                                     INNER JOIN UserMaster UM WITH (NOLOCK) ON ms.UserID = um.UserID
                                     INNER JOIN SubmissionTXN stxn WITH (NOLOCK) ON ms.MultipleSelectionID = stxn.MultipleSelectionID -- and ss.ActionID=3
                                     INNER JOIN SubmissionMaster subm WITH (NOLOCK) ON stxn.SubmissionID = subm.SubmissionID
                                                                                       AND ((@RoleID IN(8,35,36) and um.RoleID in (8,35,36) 
																						OR (@RoleID = 0 and 1 = 1)))                                                                                                          
                                                                                       AND SubmissionStatus = 2
                                                                                       AND ((@LoggedInRole <> 0
                                                                                             AND um.UserID IN
                                                                                            (
                                                                                                SELECT Userid
                                                                                                FROM @tblUserID
                                                                                            ))
                                                                                            OR (@LoggedInRole = 0
                                                                                                AND 1 = 1))
                                WHERE ActionTaken = 3
                            ) submision
                            INNER JOIN SingleSelection ss ON ss.SelectionID = submision.SelectionID
                            INNER JOIN Selection s ON ss.SelectionID = s.SelectionID
                            INNER JOIN MultipleSelection ms ON ss.SelectionID = ms.SelectionID
                                                               --AND ms.ActionTaken = ss.ActionID
                                                               AND ms.ActionTaken >= 3
                            WHERE ms.ActionTakenDate >= @StartDate
                                  AND ms.ActionTakenDate <= @EndDate
                                  AND submision.UserID = CASE
                                                             WHEN @UserId = 0
                                                             THEN submision.UserID
                                                             ELSE @UserId
                                                         END
								AND ms.CompanyID = @CompanyID
                            GROUP BY s.RequirementID,
                                     submision.UserID;
                 END;
             IF(@RoleID IN(10,31,32,37) OR @LoggedInRole <> 0) ----  10,31,32,37 = SA Role
                 BEGIN
                     INSERT INTO #DailyReport
                            SELECT s.RequirementID,
                                   x.UserID,
                                   SUM(CASE
                                           WHEN MS.ActionTaken = 3
                                                AND SubmissionStatus = 2
                                           THEN 1
                                           ELSE 0
                                       END) AS Submission,
                                   SUM(CASE
                                           WHEN MS.ActionTaken = 4
                                           THEN 1
                                           ELSE 0
                                       END) AS Shortlisted,
                                   SUM(CASE
                                           WHEN MS.ActionTaken = 5
                                           THEN 1
                                           ELSE 0
                                       END) AS Interview,
                                   SUM(CASE
                                           WHEN MS.ActionTaken = 7
                                           THEN 1
                                           ELSE 0
                                       END) AS Hired,
                                   0 Email,
                                   0 AS Calls,
                                   0 AS VM
                            FROM
                            (
                                SELECT SelectionID,
                                       um.UserID
                                FROM MultipleSelection ms
                                     INNER JOIN UserMaster um ON um.UserID = ms.UserID
                                WHERE RoleID IN(10,31,32,37)
                                      AND um.UserID = CASE
                                                          WHEN @UserId = 0
                                                          THEN um.UserID
                                                          ELSE @UserId
                                                      END
                                      AND ((@LoggedInRole <> 0
                                            AND um.UserID IN
                                           (
                                               SELECT Userid
                                               FROM @tblUserID
                                           ))
                                           OR (@LoggedInRole = 0
                                               AND 1 = 1))
                            ) x
                            INNER JOIN SingleSelection ss WITH (NOLOCK) ON ss.SelectionID = x.SelectionID
                                                                           AND ss.ActionID IN(3, 4, 5, 6, 7)
                            INNER JOIN MultipleSelection ms WITH (NOLOCK) ON ms.SelectionID = x.SelectionID --AND ms.ActionTaken = ss.ActionID
                            INNER JOIN Selection s ON s.SelectionID = x.SelectionID
                            LEFT OUTER JOIN SubmissionTXN stxn WITH (NOLOCK) ON ms.MultipleSelectionID = stxn.MultipleSelectionID -- and ss.ActionID=3
                            LEFT OUTER JOIN SubmissionMaster subm WITH (NOLOCK) ON stxn.SubmissionID = subm.SubmissionID
                            WHERE MS.ActionTakenDate BETWEEN DATEADD(hour, -3, @StartDate) AND @EndDate
                                  AND MS.ActionTaken >= 3
								  AND ms.CompanyID = @CompanyID
                            GROUP BY s.RequirementID,
                                     x.UserID;
                 END;
             IF(@RoleID IN(13,14) OR @LoggedInRole <> 0)  ----  13,14 = TL Role
                 BEGIN
                     INSERT INTO #DailyReport
                            SELECT s.RequirementID,
                                   um.UserID,
                                   SUM(CASE
                                           WHEN MS.ActionTaken = 3
                                                AND SubmissionStatus = 2
                                           THEN 1
                                           ELSE 0
                                       END) AS Submission,
                                   SUM(CASE
                                           WHEN MS.ActionTaken = 4
                                           THEN 1
                                           ELSE 0
                                       END) AS Shortlisted,
                                   SUM(CASE
                                           WHEN MS.ActionTaken = 5
                                           THEN 1
                                           ELSE 0
                                       END) AS Interview,
                                   SUM(CASE
                                           WHEN MS.ActionTaken = 7
                                           THEN 1
                                           ELSE 0
                                       END) AS Hired,
                                   0 Email,
                                   0 AS Calls,
                                   0 AS VM
                            FROM SingleSelection ss WITH (NOLOCK)
                                 INNER JOIN Selection s ON s.SelectionID = ss.SelectionID
                                 INNER JOIN MultipleSelection ms WITH (NOLOCK) ON ms.SelectionID = ss.SelectionID --AND ms.ActionTaken = ss.ActionID
                                 INNER JOIN UserMaster um ON um.UserID = ms.UserID
                                 LEFT OUTER JOIN SubmissionTXN stxn WITH (NOLOCK) ON ms.MultipleSelectionID = stxn.MultipleSelectionID -- and ss.ActionID=3
                                 LEFT OUTER JOIN SubmissionMaster subm WITH (NOLOCK) ON stxn.SubmissionID = subm.SubmissionID
                            WHERE ss.ActionID IN(3, 4, 5, 6, 7)
                                 AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
                                 AND MS.ActionTaken >= 3
                                 AND um.UserID = CASE
                                                     WHEN @UserId = 0
                                                     THEN um.UserID
                                                     ELSE @UserId
                                                 END
                                 AND ((@LoggedInRole <> 0
                                       AND um.UserID IN
                                      (
                                          SELECT Userid
                                          FROM @tblUserID
                                      ))
                                      OR (@LoggedInRole = 0))
                                 AND um.RoleID IN(13,14)
								 AND ms.CompanyID = @CompanyID
                            GROUP BY s.RequirementID,
                                     um.UserID;
                 END;
             IF(@RoleID <> 0 OR @LoggedInRole <> 0)
                 BEGIN
                     INSERT INTO #DailyReport
                            SELECT RequirementID,
                                   etc.UserID,
                                   0 AS Submission,
                                   0 AS shortlisted,
                                   0 AS Interview,
                                   0 AS Hired,
                                   COUNT(0) Email,
                                   0 AS Calls,
                                   0 AS VM
                            FROM EmailToCandidate etc WITH (NOLOCK)
                                 INNER JOIN EmailToCandidateTxn extx WITH (NOLOCK) ON extx.EmailToCandidateID = etc.EmailToCandidateID
                                 INNER JOIN UserMaster UM WITH (NOLOCK) ON etc.UserID = um.UserID
                            WHERE etc.EmailSentDate >= CASE
                                                           WHEN @RoleID = 10
                                                                OR @LoggedInRole = 10
                                                           THEN DATEADD(hour, -3, @StartDate)
                                                           ELSE @StartDate
                                                       END
                                  AND etc.EmailSentDate <= @EndDate
                                  AND RequirementID IS NOT NULL
                                  AND um.UserID = CASE
                                                      WHEN @UserId = 0
                                                      THEN um.UserID
                                                      ELSE @UserId
                                                  END
                                  AND ((@LoggedInRole <> 0
                                        AND um.UserID IN
                                       (
                                           SELECT Userid
                                           FROM @tblUserID
                                       ))
                                       OR (@LoggedInRole = 0))
                                  AND um.RoleID = CASE
                                                      WHEN @RoleID <> 0
                                                      THEN @RoleID
                                                      ELSE um.RoleID
                                                  END
								AND etc.CompanyID = @CompanyID
                            GROUP BY RequirementID,
                                     etc.UserID
                            UNION ALL
                            SELECT RequirementID,
                                   um.UserID,
                                   0 AS Submission,
                                   0 AS shortlisted,
                                   0 AS Interview,
                                   0 AS Hired,
                                   0 Email,
                                   COUNT(0) AS Calls,
                                   SUM(CASE
                                           WHEN TemplateID IN(12, 19)
                                           THEN 1
                                           ELSE 0
                                       END) AS VM
                            FROM CallConversation CC WITH (NOLOCK)
                                 INNER JOIN CandidateCallConversationTxn CCT WITH (NOLOCK) ON CCT.CallConversationID = CC.CallConversationID
                                 INNER JOIN UserMaster UM WITH (NOLOCK) ON CCT.UserID = um.UserID
                            WHERE CandidateCallConversationDate >= CASE
                                                                       WHEN @RoleID = 10
                                                                       THEN DATEADD(hour, -3, @StartDate)
                                                                       ELSE @StartDate
                                                                   END
                                  AND CandidateCallConversationDate <= @EndDate
                                  AND um.UserID = CASE
                                                      WHEN @UserId = 0
                                                      THEN um.UserID
                                                      ELSE @UserId
                                                  END
                                  AND ((@LoggedInRole <> 0
                                        AND um.UserID IN
                                       (
                                           SELECT Userid
                                           FROM @tblUserID
                                       ))
                                       OR (@LoggedInRole = 0
                                           AND 1 = 1))
                                  AND um.RoleID = CASE
                                                      WHEN @RoleID <> 0
                                                      THEN @RoleID
                                                      ELSE um.RoleID
                                                  END
									AND CC.CompanyID = @CompanyID
                            GROUP BY RequirementID,
                                     um.UserID;
                 END;


             SELECT s.RequirementID,
                    rm.RequirementCode,
                    jtm.JobTitleText,
                    um.DisplayUserName,
                    clm.ClientName,
                    STUFF(
                         (
                             SELECT DISTINCT
                                    ' '+ SearchString + '<br /> '
                             FROM RequirementSearchString rss WITH (NOLOCK)
                             WHERE rss.RequirementID = s.RequirementID
                             FOR XML PATH(''), TYPE
                         ).value('.', 'NVARCHAR(MAX)'), 1, 1, '') Keywords,
                    STUFF(
                         (
                             SELECT ', '+DisplayUserName
                             FROM RequirementAssignTxn rat
                                  INNER JOIN UserMaster um WITH (NOLOCK) ON rat.UserID = um.UserID
                             WHERE rat.RequirementID = s.RequirementID
                                   AND IsRequirementAssignedActive = 1
                             FOR XML PATH(''), TYPE
                         ).value('.', 'NVARCHAR(MAX)'), 1, 2, ' ') TR,
                    s.Submission,
                    s.Shortlisted,
                    s.Interview,
                    s.Hired,
                    s.Email,
                    s.Calls,
                    s.VM,
                    rm.CreatedDate,
                    TeamLeadEmail =
             (
                 SELECT TOP 1 UserEmail
                 FROM UserMaster um
                 WHERE IsActive = 1
						--AND UserID = rut.TeamLead
						AND  ((rut.TeamLead = 1327 AND UserID = 252)
								OR
							  (rut.TeamLead <> 1327 AND UserID = rut.TeamLead )) -- Handle Divya TL ID to divya@rangam.com
             ),
                    AccountManagerEmail =
             (
                 SELECT TOP 1 UserEmail
                 FROM UserMaster um
                 WHERE IsActive = 1
                       AND UserID = rut.AccountManager
             )	,
			 COUNT(1) OVER() AS TotalCount
             FROM
             (
                 SELECT t1.RequirementID,
                        t1.UserID,
                        MAX(t1.Submission) AS Submission,
                        MAX(t1.Shortlisted) AS Shortlisted,
                        MAX(t1.Interview) AS Interview,
                        MAX(t1.Hired) AS Hired,
                        MAX(t1.email) AS Email,
                        MAX(t1.Calls) AS Calls,
                        MAX(t1.VM) AS VM
                 FROM #DailyReport t1
                 GROUP BY RequirementID,
                          UserID
             ) s
             INNER JOIN RequirementMaster rm WITH (NOLOCK) ON rm.RequirementID = s.RequirementID
             INNER JOIN JobTitleMaster jtm WITH (NOLOCK) ON rm.JobTitleID = jtm.JobTitleID
             INNER JOIN ClientMaster clm WITH (NOLOCK) ON clm.ClientID = rm.ClientID
             INNER JOIN UserMaster um WITH (NOLOCK) ON um.UserID = s.UserID
             INNER JOIN RequirementUserTxn rut WITH (NOLOCK) ON rm.RequirementID = rut.RequirementID
			 WHERE 
			  ((@Inhouse>0 AND 1=1)
								OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LoggedInUserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LoggedInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LoggedInUserID)
								))))
			 ORDER BY UM.DisplayUserName
             OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY
             OPTION(RECOMPILE);
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

