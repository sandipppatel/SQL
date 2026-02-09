
CREATE PROCEDURE [Beta_usp_Get_Notification_Count]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 11-09-2018
-- Description	: Get the notification count
----------------------------------------------------------------------------------------------------
--Update History :-
----------------------------------------------------------------------------------------------------
--SrNo.                        UpdatedDate                    UpdatedBy                     Description
--1.						   09 Jan 2024					  Kruti Tur						Added Condition : NotificationID in (1) and 1 = 1 | cab - 10137
--2                            17-Jan-2024					  Kruti tur                     Kept back : ' AND CN.UserID = @UserID ' condition 
--3							   03-July-2024					  Shailesh Desai				CAB ID : 10470 RequirementUpdateCount
-- =============================================
@UserID INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @StartDate DATETIME = NULL
				,@EndDate DATETIME = NULL

		SET @StartDate = DATEADD(DAY, 2 - DATEPART(WEEKDAY, GETDATE()), CAST(GETDATE() AS DATE))
		SET @EndDate = DATEADD(DAY, 6 - DATEPART(WEEKDAY, GETDATE()), CAST(GETDATE() AS DATE))

		DECLARE @USERtbl TABLE (USERIDS INT)

		INSERT INTO @USERtbl
			 Select @UserID as USERID
				    UNION 
			SELECT URA.USERID 
			FROM UserMaster U WITH(NOLOCK) INNER JOIN 
				UserReportAuthority URA WITH(NOLOCK) ON U.USERID = URA.UserID
				INNER JOIN UserMaster UM WITH(NOLOCK) ON URA.ParentUserID = UM.UserID 
			WHERE UM.UserID = @UserID AND U.IsActive = 1


			
--user goal 
			DECLARE @Weeks table(Dates datetime,theDayName varchar(20),DayofWkNum int)
			DECLARE @DateWiseGoals TABLE(UserID INT,SubmissionGoal INT ,HiresGoal INT,InterviewGoal INT,GPGoal INT)

			declare @DefaultGoal INT=1
			

			DECLARE @datediff INT=DATEDIFF(DAY,@startDate,@EndDate)
			DECLARE @Month INT=0
			IF(@datediff>=28)
				BEGIN
					SELECT @Month=DateDiff(Month, @startDate, dateadd(day,1,EOMONTH(@EndDate)))
				END
			
			;WITH ctedaterange AS
						 (SELECT @StartDate as dates
						 ,DATEpart(dw,CAST(@StartDate as  DATE)) as DayofWkNum
						 ,DATENAME(dw,@StartDate) as theDayName
						  UNION ALL
						  SELECT  DATEADD(day, 1, dates)
						  ,DATEpart(dw,CAST(DATEADD(day, 1, dates) as  DATE)) as DayofWkNum
						  ,DATENAME(dw,DATEADD(day, 1, dates)) as theDayName
						FROM ctedaterange
						   WHERE DATEADD(day, 1, dates) <= @EndDate
						 )
					 INSERT INTO @Weeks(Dates,theDayName,DayofWkNum)
					SELECT [dates],theDayName,DayofWkNum              
					FROM   ctedaterange where DayofWkNum not in (1,7)
					OPTION (maxrecursion 0)

			IF(@Month>0)
				BEGIN
					INSERT INTO @DateWiseGoals(UserID,SubmissionGoal,InterviewGoal,HiresGoal,GPGoal)
					SELECT up.UserID
					,TotalSubmissionGoals=(SubmissionGoal)*@Month
					,TotalInterviewGoals=(InterviewGoal)*@Month
					,TotalHiresGoals=(StartGoal)*@Month
					,TotalGPGoal=(GPGoal)*@Month
					 from userperformancegoals up WITH(NOLOCK)				
						where up.GoalStartDate<=@Startdate AND up.GoalEndDate>=@EndDate	
				END
			ELSE
				BEGIN
					INSERT INTO @DateWiseGoals(UserID,SubmissionGoal,InterviewGoal,HiresGoal,GPGoal)
					SELECT up.UserID
					,TotalSubmissionGoals=CASE WHEN SUM(SubmissionGoal)<=1 THEN @DefaultGoal ELSE SUM(SubmissionGoal) END 
					,TotalInterviewGoals=CASE WHEN SUM(InterviewGoal)<=1 THEN @DefaultGoal ELSE SUM(InterviewGoal) END
					,TotalHiresGoals=CASE WHEN SUM(HiresGoal)<=1 THEN @DefaultGoal ELSE SUM(HiresGoal) END 
					,TotalGPGoal=CASE WHEN SUM(GPGoal)<=1 THEN @DefaultGoal ELSE SUM(GPGoal)  END
					 FROM @Weeks
					INNER JOIN Beta_vw_User_Goals up WITH(NOLOCK)				
						ON Dates between up.GoalStartDate AND up.GoalEndDate					
					GROUP BY USERID				
				END
			
		  
			--end of the user goal
							

		DECLARE @NumberOfDays INT = 0		SET @NumberOfDays = dbo.UDF_GetWorkDaysRemoveWeekend (@StartDate,@EndDate)

		;WITH CTE AS(
			select (SELECT COUNT(0) FROM CloudNotification WITH(NOLOCK)	WHERE  NotificationID NOT IN(14,15)
				AND NotificationRequestDateTime <= GETDATE() 
				AND UserID = @UserID
				--AND ((NotificationID in (1) and 1 = 1)OR(NotificationID not in (1) and UserID = @UserID))  
				AND CAST(CAST(NotificationRequestDateTime as varchar(12)) as datetime) = CAST(GETDATE() as date)
				AND IsRead = 0 ) as TotalNotify
				
			,(SELECT COUNT(0)  FROM CloudNotification WITH(NOLOCK)	WHERE UserID=@UserID 
				AND NotificationID in(14,15)
				AND NotificationRequestDateTime <= getdate() 
				AND cast(cast(NotificationRequestDateTime as varchar(12)) as datetime) = cast(getdate() as date)
				AND IsRead = 0
				)as ReviewNotify
			

			--,AchieveSumissionGoal = 40
			--,AchieveInterviewGoal = 6
			--,AchieveStartGoal = 1
			--,SubmissionGoal = 60
			--,InterviewGoal = 10
			--,StartGoal = 4

			,AchieveSumissionGoal = ISNULL((
					SELECT COUNT(MS.ActionTaken) AS Submitted
					FROM MultipleSelection MS WITH (NOLOCK)
					INNER JOIN SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
					INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					WHERE MS.UserID IN(Select * FROM @USERtbl) --= UM.UserID
						AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
						AND SM.SubmissionStatus = 2
						AND SS.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)
					), 0)

			,AchieveInterviewGoal = isnull((
					SELECT Count(0)
					FROM MultipleSelection ms WITH (NOLOCK)
					INNER JOIN (
						SELECT Ms.SelectionID AS SelectionID
						FROM MultipleSelection MS WITH (NOLOCK)
						INNER JOIN InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID
						INNER JOIN InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID
						INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
						WHERE IM.InterviewDateTime BETWEEN @StartDate AND @EndDate
							AND ActionTaken = 5
							AND SS.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)
						) interview ON interview.SelectionID = ms.SelectionID
						INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					WHERE ms.UserID IN(Select * FROM @USERtbl) --= UM.UserID
						AND ActionTaken = 3
						AND SS.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)
					), 0)

			,AchieveStartGoal = isNull( (SELECT Count(s.SelectionID)
					FROM dbo.Selection AS S WITH (NOLOCK)
					INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					LEFT JOIN (
						SELECT MS1.UserID
							,MS1.SelectionID
						FROM MultipleSelection MS1 WITH (NOLOCK)
						WHERE MS1.ActionTaken = 3
						) UMst ON UMst.SelectionID = S.SelectionID
					LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
					LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
					LEFT OUTER JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
					WHERE SS.ActionID = 7
						AND Ms.ActionTaken = 7
						AND OAM.HiringStatusID = 2						
						AND CAST( isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) AS DATE) 
											BETWEEN  CAST(ISNULL(@StartDate, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE)
												AND CAST(ISNULL(@EndDate, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE)
						AND Umst.UserID IN(Select * FROM @USERtbl) --= Um.UserID
						AND S.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)
						),0)

			
			,SubmissionGoal = UserGoal.TotalSubmissionGoals
			,InterviewGoal = UserGoal.TotalInterviewGoals
					--(CAST( ISNULL((Select SUM(v.val) from (
					--	(SELECT  1 aa, (CASE WHEN U.RoleID=14 THEN ((COUNT(1) * 2 * @NumberOfDays)*20)/100 -- TL
					--			WHEN U.RoleID=8 THEN ((COUNT(1) * 1.6 * @NumberOfDays)*20)/100  -- TR
					--			WHEN U.RoleID=35 THEN ((COUNT(1) * 1.2 * @NumberOfDays)*20)/100 -- JR.TR
					--			WHEN U.RoleID=34 THEN  ((COUNT(1) * 2 * @NumberOfDays)*20)/100 -- SR.TR
					--			WHEN U.RoleID=13 THEN  ((COUNT(1) * 2 * @NumberOfDays)*20)/100 --ATL
					--			END)val
					--			FROM UserMaster U WITH (NOLOCK)
					--			JOIN RoleMaster AS RM WITH (NOLOCK) ON UM.RoleID=RM.RoleID
					--			WHERE  U.IsActive=1 AND U.UserID IN(Select * FROM @USERtbl) --=UM.UserID
					--			Group by u.RoleID
					--			))v
					--			group by aa),1) AS NUMERIC))
			,StartGoal =UserGoal.TotalHiresGoals
					 --(CAST( ISNULL((Select SUM(v.val) from (
						
						--(SELECT  1 aa, (CASE WHEN U.RoleID=14 THEN ((COUNT(1) * 2 * @NumberOfDays)*5)/100 -- TL
						--		WHEN U.RoleID=8 THEN ((COUNT(1) * 1.6 * @NumberOfDays)*5)/100  -- TR
						--		WHEN U.RoleID=35 THEN  ((COUNT(1) * 1.2 * @NumberOfDays)*5)/100 -- JR.TR
						--		WHEN U.RoleID=34 THEN  ((COUNT(1) * 2 * @NumberOfDays)*5)/100 -- SR.TR
						--		WHEN U.RoleID=13 THEN  ((COUNT(1) * 2 * @NumberOfDays)*5)/100 --ATL
						--		END)val
						--		FROM UserMaster U WITH (NOLOCK)
						--		JOIN RoleMaster AS RM WITH (NOLOCK) ON UM.RoleID=RM.RoleID
						--		WHERE  U.IsActive=1 AND U.UserID IN(Select * FROM @USERtbl) --=UM.UserID
						--		Group by u.RoleID
						--		)
								
						--		)v
						--		group by aa),1) AS NUMERIC))
			 ,BirthdayNotifyCount=(SELECT count(CandidateID) FROM CandidateMaster 
						 WITH(NOLOCK) WHERE MONTH(CAST(Birthdate as date)) = MONTH(GETDATE()) AND   DAY(CAST(Birthdate as date)) = DAY(GETDATE()))  
												
			 ,RequirementUpdateCount = (SELECT Count(1) FROM RequirementChangedLog WITH(NOLOCK) WHERE CAST(CreatedDate AS DATE) = CAST(GETDATE() AS DATE))
			FROM UserMaster UM WITH (NOLOCK)
			 LEFT JOIN(
					Select UserID
						,TotalSubmissionGoals=SubmissionGoal
						,TotalInterviewGoals=InterviewGoal
						,TotalHiresGoals=HiresGoal  
						,TotalGPGoal=GPGoal  
					FROM @DateWiseGoals	
				 )UserGoal On UserGoal.UserID=um.UserID
			  LEFT JOIN UserReportAuthority URA WITH (NOLOCK) ON URA.UserID = UM.UserID
			  LEFT JOIN UserMaster TLUM WITH (NOLOCK) ON TLUM.UserID = URA.ParentUserID
			  WHERE UM.UserID = @UserID
		  		)

				SELECT TotalNotify,ReviewNotify,
					AchieveSumissionGoal = CASE WHEN Convert(decimal(18,2),((CONVERT(DECIMAL(10,2),ISNULL(AchieveSumissionGoal,1))/CONVERT(DECIMAL(10,2),CASE WHEN SubmissionGoal > 0 THEN SubmissionGoal ELSE 1 END)) * 100 )) > 100 THEN 100 ELSE Convert(decimal(18,2),((CONVERT(DECIMAL(10,2),ISNULL(AchieveSumissionGoal,1))/CONVERT(DECIMAL(10,2),CASE WHEN SubmissionGoal > 0 THEN SubmissionGoal ELSE 1 END)) * 100 )) END
					,AchieveInterviewGoal = CASE WHEN Convert(decimal(18,2),((CONVERT(DECIMAL(10,2),ISNULL(AchieveInterviewGoal,1))/CONVERT(DECIMAL(10,2),CASE WHEN InterviewGoal > 0 THEN InterviewGoal ELSE 1 END)) * 100)) > 100 THEN 100 ELSE Convert(decimal(18,2),((CONVERT(DECIMAL(10,2),ISNULL(AchieveInterviewGoal,1))/CONVERT(DECIMAL(10,2),CASE WHEN InterviewGoal > 0 THEN InterviewGoal ELSE 1 END)) * 100)) END
					,AchieveStartGoal = CASE WHEN Convert(decimal(18,2),((CONVERT(DECIMAL(10,2),ISNULL(AchieveStartGoal,1))/CONVERT(DECIMAL(10,2),CASE WHEN StartGoal > 0 THEN StartGoal ELSE 1 END)) * 100)) > 100 THEN 100 ELSE Convert(decimal(18,2),((CONVERT(DECIMAL(10,2
),ISNULL(AchieveStartGoal,1))/CONVERT(DECIMAL(10,2),CASE WHEN StartGoal > 0 THEN StartGoal ELSE 1 END)) * 100)) END
					,CASE WHEN SubmissionGoal > 0 THEN SubmissionGoal ELSE 1 END SubmissionGoal
					,CASE WHEN InterviewGoal > 0 THEN InterviewGoal ELSE 1 END InterviewGoal
					,CASE WHEN StartGoal > 0 THEN StartGoal ELSE 1 END AS StartGoal	
					,BirthdayNotifyCount	
					,RequirementUpdateCount
				FROM CTE
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

