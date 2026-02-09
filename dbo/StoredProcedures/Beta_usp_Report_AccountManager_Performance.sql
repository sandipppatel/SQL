
CREATE PROCEDURE [Beta_usp_Report_AccountManager_Performance]
/*
Author: Shailesh Desai
Created On : 13-March-2024
Decription : Summary Report of Account Manager Performance details with users. (FOR EXE: Based on Director of Fulfillment & Client Engagement Role )
Parameters : Exec Beta_usp_Report_AccountManager_Performance   1, 20,1, '2021-01-01'  , '2021-12-31','1330,1302,1202',1,55
----------------------------------------------------------------------------------------------------
Update History :-
----------------------------------------------------------------------------------------------------
SrNo.                        UpdatedDate                    UpdatedBy                     Description
1.							 4 June 2024					Vaibhavi					  CAB 10528 - If CountryID is 0, no records found issue fix

DECLARE
*/
@PageNo    INT            = 1,
@PageSize  INT            = 20,
@Active    BIT            = 1,
@StartDate DATETIME       = NULL, -- '2017-03-07',
@EndDate   DATETIME       = NULL, -- '2020-05-07',
@UserID    INT   		  = 0, --'432,1441', 
@CompanyID TINYINT        = 1 ,
@LogInUserID INT       	  = 0,
@CountryID INT			  = 1

AS
	    BEGIN
         BEGIN TRY
             SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
             SET NOCOUNT ON;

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
					FROM    UserReportAuthority d
					WHERE   d.ParentUserID = @UserID					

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
			

			--Select * from 	 @tblUser
			--Select * from 	 #Users
             
			;WITH Recs as (
			 SELECT DISTINCT um.UserID,
                    um.DisplayUserName,                    
                    Shortlisted = Shortlisted.Counts,
					Rejected = Rejected.Counts,
                    Interview = Interview.Counts,
					InterviewCompleted = InterviewCompleted.Counts,
                    Hires = Hires.Counts,
					OfferReceived = OfferReceived.Counts,
                    Calls = Calls.Counts,					
                    Emails = Emails.Counts,
					SMS = SMS.Counts,
					COUNT(0) OVER() AS TotalCount			
			FROM UserMaster UM WITH (NOLOCK) 
				--Shortlisted
                LEFT JOIN(
                 SELECT COUNT(MS.SelectionID) AS Counts,
                        MSAction.UserID
                 FROM MultipleSelection MS WITH (NOLOCK)
                      INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                      INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3
                                                                             AND MSAction.SelectionID = Ms.SelectionID
						INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=SS.RequirementID
                 WHERE ((@Inhouse>0 AND 1=1)
									OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
								))))
					AND Ms.CompanyID = @CompanyID
					AND ((@CountryID = 0 AND 1=1) OR (@CountryID > 0 AND RM.CountryID = @CountryID))  
                       AND Ms.ActionTaken = 4
                       AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
                       AND SS.CandidateID NOT IN
                 (
                     SELECT CandidateID
                     FROM CandidatePortal WITH (NOLOCK)
                     WHERE PortalNameID = 18
                 )
                 GROUP BY MSAction.UserID
             ) Shortlisted ON Shortlisted.UserID = um.UserID 
			 --Rejected			 
                LEFT JOIN(
                 SELECT COUNT(MS.SelectionID) AS Counts,
                        MSAction.UserID
                 FROM MultipleSelection MS WITH (NOLOCK)
                      INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                      INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 9
                                                                             AND MSAction.SelectionID = Ms.SelectionID
						INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=SS.RequirementID
                 WHERE ((@Inhouse>0 AND 1=1)
									OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
								))))
					AND Ms.CompanyID = @CompanyID
					AND ((@CountryID = 0 AND 1=1) OR (@CountryID > 0 AND RM.CountryID = @CountryID))   
                       AND Ms.ActionTaken = 9
                       AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
                       AND SS.CandidateID NOT IN
                 (
                     SELECT CandidateID
                     FROM CandidatePortal WITH (NOLOCK)
                     WHERE PortalNameID = 18
                 )
                 GROUP BY MSAction.UserID
             ) Rejected ON Rejected.UserID = um.UserID 

			 ----Interview			 
			 LEFT JOIN(                 
                 SELECT COUNT(1) AS Counts,
						ActionTakenByUserID as UserID
       				   FROM [dbo].[VW_Interview]  I
					   LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=I.RequirementID
                 WHERE 
				 ((@Inhouse>0 AND 1=1)
									OR( @Inhouse=0 AND 
								(I.ClientID<>@InHouseClientID
								OR (I.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = i.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = i.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = i.RequirementID and  a.AccountManager= @LogInUserID)
								))))
					AND i.ActionTakenDate BETWEEN CAST(@StartDate as date) AND CAST(@EndDate as date)
                    AND ((@CountryID = 0 AND 1=1) OR (@CountryID > 0 AND RM.CountryID = @CountryID))   
                 GROUP BY I.ActionTakenByUserID
             ) Interview ON Interview.UserID = um.UserID 
			 --InterView Completed
			 LEFT JOIN(                 
                 SELECT COUNT(1) AS Counts,
						ActionTakenByUserID as UserID
       				   FROM [dbo].[VW_Interview]  IC
					   LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=IC.RequirementID
                 WHERE ((@Inhouse>0 AND 1=1)
									OR( @Inhouse=0 AND 
								(IC.ClientID<>@InHouseClientID
								OR (IC.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = IC.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = IC.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = IC.RequirementID and  a.AccountManager= @LogInUserID)
								))))
					AND IC.ActionTakenDate BETWEEN CAST(@StartDate as date) AND CAST(@EndDate as date)
					AND IC.InterviewResultID  = 3  
					AND ((@CountryID = 0 AND 1=1) OR (@CountryID > 0 AND RM.CountryID = @CountryID))
                 GROUP BY IC.ActionTakenByUserID
             ) InterviewCompleted ON InterviewCompleted.UserID = um.UserID 
			 ----Hires
             LEFT JOIN(
                 SELECT COUNT(S.SelectionID) AS Counts,
                        MSAction.UserID
                 FROM dbo.Selection AS S WITH (NOLOCK)
                      INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                      INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                      INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 7
                                                                             AND MSAction.SelectionID = Ms.SelectionID
                      INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                      INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                      LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                      LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                      LEFT OUTER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                 	INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=S.RequirementID
                 WHERE ((@Inhouse>0 AND 1=1)
									OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
								))))
					AND  Ms.CompanyID = @CompanyID
					AND ((@CountryID = 0 AND 1=1) OR (@CountryID > 0 AND RM.CountryID = @CountryID))
                       AND SS.ActionID = 7
                       AND Ms.ActionTaken = 7
                       AND OAM.HiringStatusID = 2
                       AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
                       AND S.CandidateID NOT IN
                 (
                     SELECT CandidateID
                     FROM CandidatePortal WITH (NOLOCK)
                     WHERE PortalNameID = 18
                 )
                 GROUP BY MSAction.UserID
             ) Hires ON Hires.UserID = um.UserID 
			 ----OfferReceived
			 LEFT JOIN(
                 SELECT COUNT(S.SelectionID) AS Counts,
                        MSAction.UserID
                 FROM dbo.Selection AS S WITH (NOLOCK)
                      INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                      INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                      INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 6
                                                                             AND MSAction.SelectionID = Ms.SelectionID
                      INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=S.RequirementID
                 WHERE ((@Inhouse>0 AND 1=1)
									OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
								))))
					AND  Ms.CompanyID = @CompanyID
					AND ((@CountryID = 0 AND 1=1) OR (@CountryID > 0 AND RM.CountryID = @CountryID))
                       --AND SS.ActionID = 6
                       AND Ms.ActionTaken = 6
                      AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate					
                       AND S.CandidateID NOT IN
                 (
                     SELECT CandidateID
                     FROM CandidatePortal WITH (NOLOCK)
                     WHERE PortalNameID = 18
                 )
                 GROUP BY MSAction.UserID
             ) OfferReceived ON OfferReceived.UserID = um.UserID 
                  ----Calls
                  LEFT JOIN
             (
                 SELECT COUNT(1) AS Counts,
                        CCCT.UserID
                 FROM CallConversation CC WITH (NOLOCK)
                      INNER JOIN CandidateCallConversationTxn CCCT WITH (NOLOCK) ON CCCT.CallConversationID = CC.CallConversationID
                 	LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=CCCT.RequirementID
                 WHERE ((@Inhouse>0 AND 1=1)
									OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR ISNULL(RM.RequirementID,0)=0
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
								))))
					AND  CC.CompanyID = @CompanyID
					AND ((@CountryID = 0 AND 1=1) OR (@CountryID > 0 AND RM.CountryID = @CountryID))
                       AND CandidateCallConversationDate BETWEEN @StartDate AND @EndDate                       
					   AND CCCT.CandidateID NOT IN
                 (
                     SELECT CandidateID
                     FROM CandidatePortal WITH (NOLOCK)
                     WHERE PortalNameID = 18
                 )
                 GROUP BY CCCT.UserID
             ) Calls ON Calls.UserID = Um.UserID 			 
			 --Email
			 LEFT JOIN
             (
                 SELECT COUNT(1) AS Counts,
                        ETC.UserID
                 FROM EmailToCandidate etc WITH (NOLOCK)
                      INNER JOIN EmailToCandidateTxn extx WITH (NOLOCK) ON extx.EmailToCandidateID = etc.EmailToCandidateID
                 LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=etc.RequirementID
                 WHERE ((@Inhouse>0 AND 1=1)
									OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR ISNULL(RM.RequirementID,0)=0
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
								))))
					AND   etc.CompanyID = @CompanyID
                       AND etc.RequirementID IS NOT NULL
                       AND ETC.EmailSentDate BETWEEN @StartDate AND @EndDate
					   AND ((@CountryID = 0 AND 1=1) OR (@CountryID > 0 AND RM.CountryID = @CountryID))
                 GROUP BY ETC.UserID
             ) Emails ON Emails.UserID = UM.UserID  

			 --SMS			 
			 LEFT JOIN
             (
                 SELECT COUNT(1) AS Counts,
                        sms.UserID
                 FROM SMSMaster sms WITH (NOLOCK)                      
                 LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=sms.RequirementID
                 WHERE ((@Inhouse>0 AND 1=1)
									OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR ISNULL(RM.RequirementID,0)=0
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
								))))
						AND   sms.CompanyID = @CompanyID
                        AND sms.RequirementID IS NOT NULL
                        AND sms.SMSDateTime BETWEEN @StartDate AND @EndDate
						AND ((@CountryID = 0 AND 1=1) OR (@CountryID > 0 AND RM.CountryID = @CountryID))
                 GROUP BY sms.UserID
             ) SMS ON SMS.UserID = UM.UserID			                   
			INNER JOIN @tblUser URA ON URA.UserID = UM.UserID
            INNER JOIN UserMaster TLUM WITH (NOLOCK) ON TLUM.UserID = URA.ParentUserID
			LEFT JOIN UserReportAuthority reportingUser WITH (NOLOCK) ON reportingUser.UserID = UM.UserID
			LEFT JOIN UserMaster ParentreportingUser WITH (NOLOCK) ON ParentreportingUser.UserID = reportingUser.ParentUserID
			LEFT JOIN RoleMAster userRoles WITH(NOLOCK) ON userRoles.RoleID=UM.RoleID
			LEFT JOIN RoleMAster parentRoles WITH(NOLOCK) ON parentRoles.RoleID=ParentreportingUser.RoleID		    
             WHERE UM.RoleID IN(2, 33, 34)	
				 )
				 Select * 					
				  from Recs
             ORDER BY DisplayUserName 
             OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY


             OPTION(RECOMPILE);
		  
             --================================================
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

