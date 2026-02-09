CREATE FUNCTION [dbo].[UDF_GetEligibleHarshipAmount]
(
 @UserID INT = 0,
 @QUARTERStart INT = 0,
 @QUARTEREnd INT = 0,
 @YEARStart INT  = 0,
 @YEAREnd INT  = 0
)
-- =============================================
-- Author:		Sandip Patel.
-- Create date:	6th Nov 2024
-- Description:	Get the HardshipBonus amount as per given logic.
-- EXEC command	: SELECT * FROM [dbo].[UDF_GetEligibleHarshipAmount](2182,3,3,2024,2024) 
/*
Condition 
1 -	Submission target need to be achieved as assinged to each recruiters
2 - At Least 1 hire for the month
3 - If Both these criteria's are meet, recruiter would qualify for the harsdship bonus.

*/
-- =============================================  
RETURNS @Result TABLE (MONTH INT , QUARTER INT, YEAR INT, TRUserID INT, 
			SubmissionCount INT, SubmissionGoal INT , CurrentWorking INT ,EligibleHSBonusAmount INT, Hired int , StartDate datetime , EndDate datetime, WorkingDays int) 
AS  
BEGIN
		DECLARE @TRUserTbl TABLE(ID INT not null identity(1,1), UserID int )
		IF @UserID = 0 
			BEGIN
				Insert into @TRUserTbl(UserID)
				Select UserID from UserMaster WITH(NOLOCK) Where RoleID in (8,13,35,36,14)
			END
			ELSE
			BEGIN
				Insert into @TRUserTbl(UserID)
				SELECT @UserID
			END	
		DECLARE @Min int  = 1, @max int = 0 

		 
		Select @max = max(ID) from @TRUserTbl 
		

		DECLARE @TRSubmissionDate TABLE(MONTH INT , QUARTER INT, YEAR INT, TRUserID INT, 
			ActionTaken INT , SubmissionCount INT,  SubmissionGoal INT  );
		DECLARE @TRHiredDate TABLE(MONTH INT , QUARTER INT, YEAR INT, TRUserID INT, 
			ActionTaken INT , CurrentWorking INT, Hired int, StartDate datetime , EndDate datetime, WorkingDays int );
		
		While @min <= @max
		BEGIN
			DECLARE @UID INT = 0
			Select @UID = UserID from @TRUserTbl Where ID = @min

				---------------  SUBMISSION -------------------------------------
				;WITH TRSubDate as (
				select sub.ActionTakenDate, sub.ActionTakenByUserID TRUserID, sub.ActionTaken FROM VW_Submission sub WITH(NOLOCK)
							WHERE sub.ActionTakenByUserID = @UID
							AND  DATEPART(QUARTER,sub.ActionTakenDate) BETWEEN @QUARTERStart AND @QUARTEREnd
							AND DATEPART(YEAR,sub.ActionTakenDate) BETWEEN @YEARStart AND @YEAREnd                                                     
							AND sub.SubmissionStatus = 2
							AND sub.ActionTaken = 3 
 
				),TRDataSumm as (
				Select MONTH(ActionTakenDate) Month, DATEPART(QUARTER,ActionTakenDate) QUARTER, DATEPART(YEAR,ActionTakenDate) YEAR,
					ActionTakenDate, TRUserID,  ActionTaken , 
					SubmissionGoal = (Select SubmissionGoal from [dbo].[UserPerformanceGoals] WITH(NOLOCK) 
								where  userid = @UID and ActionTakenDate between GoalStartDate	and GoalEndDate)
  
                                      
				from TRSubDate
				)
				--Select * from TRDataSumm
				insert into @TRSubmissionDate(MONTH, YEAR, QUARTER, TRUserID, ActionTaken,  SubmissionCount, SubmissionGoal)
				Select MONTH, YEAR, QUARTER, TRUserID, ActionTaken, Count(ActionTaken) SubmissionCount, 
				Min(SubmissionGoal) as SubmissionGoal
				from TRDataSumm 
				GROUP BY MONTH, YEAR, QUARTER, TRUserID, ActionTaken;



			------ Hired ------------------------------
 
			; WITH TRHiredDate as (
 
			select HR.ActionTakenDate, HR.SubmissionByUserID as TRUserID, HR.ActionTaken, HR.EmploymentStartDate, HR.EmploymentExpectedEndDate, EmploymentProjectStatusMasterID FROM VW_Hired HR
						WHERE HR.SubmissionByUserID = @UID
						AND  DATEPART(QUARTER,HR.ActionTakenDate) BETWEEN @QUARTERStart AND @QUARTEREnd
						AND DATEPART(YEAR,HR.ActionTakenDate) BETWEEN @YEARStart AND @YEAREnd                                            
						AND HR.HiringStatusID = 2
						AND HR.ActionTaken = 7 
			),TRDataSumm as (
			Select MONTH(ActionTakenDate) Month, DATEPART(QUARTER,ActionTakenDate) QUARTER, DATEPART(YEAR,ActionTakenDate) YEAR,
				ActionTakenDate, TRUserID,  ActionTaken,   EmploymentStartDate,   EmploymentExpectedEndDate, 
			 DATEDIFF(DD, CAST(EmploymentStartDate as DATE), 
					CASE WHEN CAST(EmploymentExpectedEndDate as DATE) < GETDATE() THEN CAST(EmploymentExpectedEndDate as DATE) ELSE  GETDATE() END) as WorkingDays
			,CurrentWorking= CASE WHEN CAST(EmploymentStartDate as DATE) <= GETDATE() 
								AND ((EmploymentProjectStatusMasterID IN (1) AND datediff(DD, CAST(EmploymentStartDate as DATE), getdate()) >= 30)
								OR (EmploymentProjectStatusMasterID NOT IN (1) AND datediff(DD, CAST(EmploymentStartDate as DATE), 
																								CAST(EmploymentExpectedEndDate as DATE)) >= 30))
						THEN 1 ELSE 0 END 
                                      
			from TRHiredDate
			)
			--  Select * from TRDataSumm
			INSERT INTO  @TRHiredDate(MONTH, YEAR, QUARTER, TRUserID, ActionTaken, CurrentWorking,  Hired , StartDate, EndDate, WorkingDays )
			Select MONTH, YEAR, QUARTER, TRUserID, ActionTaken, Max(CurrentWorking) CurrentWorking, count(CurrentWorking), min(EmploymentStartDate), Max(EmploymentExpectedEndDate),
			 (Select top 1 (WorkingDays) from TRDataSumm aa Where TRDataSumm.MONTH = aa.MONTH 
							and TRDataSumm.YEAR = aa.YEAR and TRDataSumm.QUARTER = aa.QUARTER 
								and min(TRDataSumm.EmploymentStartDate) = aa.EmploymentStartDate Order by WorkingDays asc) 
			from TRDataSumm 
			GROUP BY MONTH, YEAR, QUARTER, TRUserID, ActionTaken




			INSERT INTO @Result(MONTH,   QUARTER,  YEAR, sub.TRUserID, SubmissionCount,	SubmissionGoal, CurrentWorking, EligibleHSBonusAmount, Hired, StartDate, EndDate, WorkingDays)
			Select sub.MONTH,  sub.QUARTER, sub.YEAR, sub.TRUserID, SubmissionCount,	SubmissionGoal, CurrentWorking, 
			CASE WHEN SubmissionCount >= SubmissionGoal and CurrentWorking = 1 THEN 5000 ELSE 0 END EligibleHSBonusAmount, HR.Hired, HR.StartDate, HR.EndDate, HR.WorkingDays
			 from  @TRSubmissionDate sub
			LEFT JOIN @TRHiredDate Hr on Sub.Month = Hr.Month and sub.QUARTER = Hr.QUARTER and sub.YEAR = Hr.YEAR
			and sub.TRUserID = hr.TRUserID
 
		 	SET @min = @min + 1
		END

 RETURN  
END

GO

