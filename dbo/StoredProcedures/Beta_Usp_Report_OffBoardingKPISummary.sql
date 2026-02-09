CREATE PROCEDURE [Beta_Usp_Report_OffBoardingKPISummary] 

/*------------------------------------------------------------------
Author		: Sweta Rana
Creadted On	: 13-12-2019
Description	: Generate Rangam Cares KPI Summary for report.
Parameters	: 
Exec [dbo].[Beta_Usp_Report_OffBoardingKPISummary] 244, 
			  @StartDate   = '2019-01-01',
			  @EndDate   = '2019-12-31',
			 @Kpitype= 1,
			 @CompanyID= 1

-- Timely OffBoarding 
-- Created Date - Date Termination Request was done 
-- End Date  Date when Approved Checklist
-- Get no of days by date diffrence
-- Get OffBoarding of each member 
-- For Ashita it wil lbe Avg of all the executive under her 

-- ReturnOfAssests
-- Created Date - Date Termination Request was done 
-- End Date  Date when Approved Checklist
-- Get no of days by date diffrence
-- Get OffBoarding of each member 
-- For Ashita it wil lbe Avg of all the executive under her 

--AddToCobra
IF AddToCobra/ Termination of Benefits is Checked or NOT
-- IF checked THEN 100% 
-- ELSE 0%

--Documentation
-- Documentation must be Done is 5 days 
-- Created Date : Date Termination Request was done
-- Check in OffBoardingChecklistAttachment IF there is any document 
-- IF Yes calculate days  ELSE 0
-- IF Done is 5 days 100 % , Between 5-7 - 95% , <=8 days 80% else 0 

----------------------------------------------------------------------*/
@UserID    INT      = 0,
@StartDate DATETIME = NULL, ---'2019-01-01 00:00:00.000', --'2018-01-01'	   
@EndDate   DATETIME = NULL, ---'2019-12-31 00:00:00.000',--'2018-01-31'
@Kpitype   INT      = 0,
@CompanyID TINYINT  = 1,
@ReportTypeID INT = 1
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @PYearStartDate DATETIME= NULL, @PYearEndDate DATETIME= NULL, @CalVal INT= 0;
             DECLARE @RoleID INT= 0;
             SET @RoleID =
             (
                 SELECT RoleID
                 FROM UserMaster
                 WHERE UserID = @UserID
             );
             IF @Kpitype = 2
                 BEGIN
                     IF DATEDIFF(day, @StartDate, @EndDate) <= 31
                         BEGIN
                             SET @PYearStartDate = DATEADD(Month, -1, @StartDate);
                             SET @PYearEndDate = DATEADD(day, -1, @StartDate);
                         END;
                     ELSE
                     IF DATEDIFF(day, @StartDate, @EndDate) BETWEEN 32 AND 93
                         BEGIN
                             SET @PYearStartDate = DATEADD(QUARTER, -1, @StartDate);
                             SET @PYearEndDate = DATEADD(day, -1, @StartDate);
                         END;
                     ELSE
                         BEGIN
                             SET @PYearStartDate = DATEADD(YEAR, -1, @StartDate);
                             SET @PYearEndDate = DATEADD(YEAR, -1, @EndDate);
                         END;;
                 END;
             ELSE
                 BEGIN
                     SET @PYearStartDate = DATEADD(YEAR, -1, @StartDate);
                     SET @PYearEndDate = DATEADD(YEAR, -1, @EndDate);
                 END;
             IF DATEDIFF(day, @StartDate, @EndDate) <= 31
                 BEGIN
                     SET @CalVal = 1;
                 END;
             ELSE
             IF DATEDIFF(day, @StartDate, @EndDate) BETWEEN 32 AND 93
                 BEGIN
                     SET @CalVal = 3;
                 END;
             ELSE
                 BEGIN
                     SET @CalVal = 12;
                 END;;


			  IF OBJECT_ID('tempdb..#CurrentYearOffboardtempCount') IS NOT NULL
                 BEGIN
                     DROP TABLE #CurrentYearOffboardtempCount;
                 END;
             CREATE TABLE #CurrentYearOffboardtempCount
             (UserID                INT,
              Username              VARCHAR(50),
              Years                 INT,
		    TimelyOffBoarding     FLoat,
              ReturnOfAssests       FLoat,
              TerminationOfBenefits FLoat,
              Documentation          FLoat,
              TotalCount            FLoat
             );
             IF OBJECT_ID('tempdb..#PreYearOffboardtempCount') IS NOT NULL
                 BEGIN
                     DROP TABLE #PreYearOffboardtempCount;
                 END;
             CREATE TABLE #PreYearOffboardtempCount
             (UserID                INT,
              Username              VARCHAR(50),
              Years                 INT,
		    TimelyOffBoarding     FLoat,
              ReturnOfAssests       FLoat,
              TerminationOfBenefits FLoat,
              Documentation          FLoat,
              TotalCount            FLoat
             );
    
    --- CURRENT YEAR --------
    ---START-----
    ;WITH OffBoardingDetails
     AS (
     SELECT CTR.ContractorTerminationRequestID,
            OffBoardingChecklistTxnID,
            CTR.CreatedBy AS UserID,
		  URA.ParentUserID as ParentUserID ,
            OffBoardingDays = CASE
                                  WHEN OBCT.IsChecklistApproved = 1
                                  THEN [dbo].UDF_GetWorkDaysRemoveWeekend(CTR.CreatedDate, OBCT.ModifiedDate)
                                  ELSE 0
                              END,
            AssestsRetrivalDays = CASE
                                      WHEN OBCT.IsChecklistApproved = 1
                                      THEN [dbo].UDF_GetWorkDaysRemoveWeekend(CTR.CreatedDate, OBCT.ModifiedDate)
                                      ELSE 0
                                  END,
            AddToCobra = CASE
                             WHEN OBCT.TerminationOfBenefits IS NOT NULL
                             THEN 1
                             ELSE 0
                         END,
     (
         SELECT CASE
                    WHEN
         (
             SELECT MAX(CreatedModifiedDate)
             FROM OffBoardingChecklistAttachment OBCA WITH (NOLOCK)
             WHERE OBCA.OffBoardingChecklistTxnID = OBCT.OffBoardingChecklistTxnID
         ) IS NOT NULL
                    THEN [dbo].UDF_GetWorkDaysRemoveWeekend
         (CTR.CreatedDate,
         (
             SELECT MAX(CreatedModifiedDate)
             FROM OffBoardingChecklistAttachment OBCA WITH (NOLOCK)
             WHERE OBCA.OffBoardingChecklistTxnID = OBCT.OffBoardingChecklistTxnID
         )
         )
                    ELSE 0
                END
     ) AS DocumentsDays
     FROM ContractorTerminationRequest CTR WITH (NOLOCK)
          INNER JOIN OffBoardingChecklistTxn OBCT WITH (NOLOCK) ON OBCT.ContractorTerminationRequestID = CTR.ContractorTerminationRequestID
		INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID=CTR.CreatedBy
		INNER JOIN UserRoles UR WITH (NOLOCK) ON UR.UserID=UM.UserID
		INNER JOIN UserReportAuthority URA WITH (NOLOCK) ON URA.UserID=UM.UserID
	   WHERE CTR.CreatedBy=@UserID
	 AND UR.RoleID=26 AND  -- Offboarding Role 
	 EXISTS(Select 1 from UserRoles WITH (NOLOCK) where UserID = CTR.CreatedBy and (RoleID = 5 OR  RoleID = 17)) -- HR OR HR Manager Role
	AND ((CAST(CTR.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate))
							
	),
     FinalOffBoarding
     AS (SELECT UserID,
         (
             SELECT CASE
                        WHEN OffBoardingDays > 0
                             AND OffBoardingDays < 5
                        THEN 70.00
                        WHEN(OffBoardingDays > = 5
                             AND OffBoardingDays <= 7)
                        THEN CAST(((95.00 * 70.00) / 100.00) AS VARCHAR)
                        WHEN(OffBoardingDays = 8)
                        THEN CAST(((80.00 * 70.00) / 100.00) AS VARCHAR)
                        ELSE 0
                    END
         ) AS TimelyOffBoardingPercentage,
         (
             SELECT CASE
                        WHEN AssestsRetrivalDays > 0
                             AND OffBoardingDays < 5
                        THEN 10.00
                        WHEN(AssestsRetrivalDays > = 5
                             AND AssestsRetrivalDays <= 7)
                        THEN CAST(((95.00 * 10.00) / 100.00) AS VARCHAR)
                        WHEN(OffBoardingDays = 8)
                        THEN CAST(((80.00 * 10.00) / 100.00) AS VARCHAR)
                        ELSE 0
                    END
         ) AS AssetsRetrivalPercentage,
         (
             SELECT CASE
                        WHEN AddToCobra = 0
                        THEN 0
                        ELSE 10.00
                    END
         ) AS AddToCobraPercentage,
         (
             SELECT CASE
                        WHEN DocumentsDays > 0
                             AND DocumentsDays < 5
                        THEN 10.00
                        WHEN(DocumentsDays > = 5
                             AND OffBoardingDays <= 7)
                        THEN CAST(((95.00 * 10.00) / 100.00) AS VARCHAR)
                        WHEN(OffBoardingDays = 8)
                        THEN CAST(((80.00 * 10.00) / 100.00) AS VARCHAR)
                        ELSE 0
                    END
         ) AS DocumentsDaysPercentage
	    ,ParentUserID
         FROM OffBoardingDetails OFBD)


    INSERT INTO #CurrentYearOffboardtempCount
             (UserID,Username,Years,TimelyOffBoarding,ReturnOfAssests, TerminationOfBenefits, Documentation,TotalCount)
     SELECT FOB.UserID,
            UM.DisplayUserName,
		  Years=DATEPART(YEAR,@EndDate),
            ISNULL(ROUND(CAST(AVG(TimelyOffBoardingPercentage) AS decimal(5,2)), 2),0)AS TimelyOffBoarding,
            ISNULL(ROUND(CAST(AVG(AssetsRetrivalPercentage) AS decimal(5,2)), 2),0) AS ReturnOfAssests,
            ISNULL(ROUND(CAST(AVG(AddToCobraPercentage) AS decimal(5,2)), 2),0) AS TerminationOfBenefits,
            ISNULL(ROUND(CAST(AVG(DocumentsDaysPercentage) AS decimal(5,2)), 2),0)AS Documentation,
		  Count(1) As TotalCount
     FROM FinalOffBoarding FOB WITH (NOLOCK)
          INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = FOB.UserID
     GROUP BY FOB.UserID,
              UM.DisplayUserName

	   UNION ALL

	   SELECT FOB.ParentUserID,
            UM.DisplayUserName,
		  Years=DATEPART(YEAR,@EndDate),
            ISNULL(ROUND(CAST(AVG(TimelyOffBoardingPercentage) AS decimal(5,2)), 2),0)AS TimelyOffBoarding,
            ISNULL(ROUND(CAST(AVG(AssetsRetrivalPercentage) AS decimal(5,2)), 2),0) AS ReturnOfAssests,
            ISNULL(ROUND(CAST(AVG(AddToCobraPercentage) AS decimal(5,2)), 2),0) AS TerminationOfBenefits,
            ISNULL(ROUND(CAST(AVG(DocumentsDaysPercentage) AS decimal(5,2)), 2),0)AS Documentation,
		  Count(1) As TotalCount
     FROM FinalOffBoarding FOB WITH (NOLOCK)
          INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = FOB.ParentUserID
	  GROUP BY FOB.ParentUserID,
              UM.DisplayUserName

    ----END -----

    ---PREVIOUS  YEAR ----
    ---START -----
     ;WITH POffBoardingDetails
     AS (
     SELECT CTR.ContractorTerminationRequestID,
            OffBoardingChecklistTxnID,
            CTR.CreatedBy AS UserID,
		  URA.ParentUserID ,
            OffBoardingDays = CASE
                                  WHEN OBCT.IsChecklistApproved = 1
                                  THEN [dbo].UDF_GetWorkDaysRemoveWeekend(CTR.CreatedDate, OBCT.ModifiedDate)
                                  ELSE 0
                              END,
            AssestsRetrivalDays = CASE
                                      WHEN OBCT.IsChecklistApproved = 1
                                      THEN [dbo].UDF_GetWorkDaysRemoveWeekend(CTR.CreatedDate, OBCT.ModifiedDate)
                                      ELSE 0
                                  END,
            AddToCobra = CASE
                             WHEN OBCT.TerminationOfBenefits IS NOT NULL
                             THEN 1
                             ELSE 0
                         END,
     (
         SELECT CASE
                    WHEN
         (
             SELECT MAX(CreatedModifiedDate)
             FROM OffBoardingChecklistAttachment OBCA WITH (NOLOCK)
             WHERE OBCA.OffBoardingChecklistTxnID = OBCT.OffBoardingChecklistTxnID
         ) IS NOT NULL
                    THEN [dbo].UDF_GetWorkDaysRemoveWeekend
         (CTR.CreatedDate,
         (
             SELECT MAX(CreatedModifiedDate)
             FROM OffBoardingChecklistAttachment OBCA WITH (NOLOCK)
             WHERE OBCA.OffBoardingChecklistTxnID = OBCT.OffBoardingChecklistTxnID
         )
         )
                    ELSE 0
                END
     ) AS DocumentsDays
     FROM ContractorTerminationRequest CTR WITH (NOLOCK)
          INNER JOIN OffBoardingChecklistTxn OBCT WITH (NOLOCK) ON OBCT.ContractorTerminationRequestID = CTR.ContractorTerminationRequestID
		INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID=CTR.CreatedBy
		INNER JOIN UserRoles UR WITH (NOLOCK) ON UR.UserID=UM.UserID
		INNER JOIN UserReportAuthority URA WITH (NOLOCK) ON URA.UserID=UM.UserID
	   WHERE CTR.CreatedBy=@UserID
	 AND UR.RoleID=26 AND  -- Offboarding Role 
	 EXISTS(Select 1 from UserRoles WITH (NOLOCK) where UserID = CTR.CreatedBy and (RoleID = 5 OR  RoleID = 17)) -- HR OR HR Manager Role
	AND ((CAST(CTR.CreatedDate AS DATE) BETWEEN @PYearStartDate AND @PYearEndDate))
							
	),
     PFinalOffBoarding
     AS (SELECT UserID,
         (
             SELECT CASE
                        WHEN OffBoardingDays > 0
                             AND OffBoardingDays < 5
                        THEN 70.00
                        WHEN(OffBoardingDays > = 5
                             AND OffBoardingDays <= 7)
                        THEN CAST(((95.00 * 70.00) / 100.00) AS VARCHAR)
                        WHEN(OffBoardingDays = 8)
                        THEN CAST(((80.00 * 70.00) / 100.00) AS VARCHAR)
                        ELSE 0
                    END
         ) AS TimelyOffBoardingPercentage,
         (
             SELECT CASE
                        WHEN AssestsRetrivalDays > 0
                             AND OffBoardingDays < 5
                        THEN 10.00
                        WHEN(AssestsRetrivalDays > = 5
                             AND AssestsRetrivalDays <= 7)
                        THEN CAST(((95.00 * 10.00) / 100.00) AS VARCHAR)
                        WHEN(OffBoardingDays = 8)
                        THEN CAST(((80.00 * 10.00) / 100.00) AS VARCHAR)
                        ELSE 0
                    END
         ) AS AssetsRetrivalPercentage,
         (
             SELECT CASE
                        WHEN AddToCobra = 0
                        THEN 0
                        ELSE 10.00
                    END
         ) AS AddToCobraPercentage,
         (
             SELECT CASE
                        WHEN DocumentsDays > 0
                             AND DocumentsDays < 5
                        THEN 10.00
                        WHEN(DocumentsDays > = 5
                             AND OffBoardingDays <= 7)
                        THEN CAST(((95.00 * 10.00) / 100.00) AS VARCHAR)
                        WHEN(OffBoardingDays = 8)
                        THEN CAST(((80.00 * 10.00) / 100.00) AS VARCHAR)
                        ELSE 0
                    END
         ) AS DocumentsDaysPercentage
	    ,ParentUserID
         FROM POffBoardingDetails OFBD)


    INSERT INTO #PreYearOffboardtempCount
             (UserID,Username,Years,TimelyOffBoarding,ReturnOfAssests, TerminationOfBenefits, Documentation,TotalCount)
     SELECT FOB.UserID,
            UM.DisplayUserName,
		  Years=DATEPART(YEAR,@PYearEndDate),
            ISNULL(ROUND(CAST(AVG(TimelyOffBoardingPercentage) AS decimal(5,2)), 2),0)AS TimelyOffBoarding,
            ISNULL(ROUND(CAST(AVG(AssetsRetrivalPercentage) AS decimal(5,2)), 2),0) AS ReturnOfAssests,
            ISNULL(ROUND(CAST(AVG(AddToCobraPercentage) AS decimal(5,2)), 2),0) AS TerminationOfBenefits,
            ISNULL(ROUND(CAST(AVG(DocumentsDaysPercentage) AS decimal(5,2)), 2),0)AS Documentation,
		  Count(1) As TotalCount

     FROM PFinalOffBoarding FOB WITH (NOLOCK)
          INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = FOB.UserID
     GROUP BY FOB.UserID,
              UM.DisplayUserName


		     UNION ALL

	   SELECT FOB.ParentUserID,
            UM.DisplayUserName,
		  Years=DATEPART(YEAR,@EndDate),
            ISNULL(ROUND(CAST(AVG(TimelyOffBoardingPercentage) AS decimal(5,2)), 2),0)AS TimelyOffBoarding,
            ISNULL(ROUND(CAST(AVG(AssetsRetrivalPercentage) AS decimal(5,2)), 2),0) AS ReturnOfAssests,
            ISNULL(ROUND(CAST(AVG(AddToCobraPercentage) AS decimal(5,2)), 2),0) AS TerminationOfBenefits,
            ISNULL(ROUND(CAST(AVG(DocumentsDaysPercentage) AS decimal(5,2)), 2),0)AS Documentation,
		  Count(1) As TotalCount
     FROM PFinalOffBoarding FOB WITH (NOLOCK)
          INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = FOB.ParentUserID
	  GROUP BY FOB.ParentUserID,
              UM.DisplayUserName

    ----END -------

    -- WHEN THERE IS Record for 1 year and Not for Other 
		    --Start --
		  DECLARE @CurrentYearCount INT=0,@PYearCount INT=0
				SET @CurrentYearCount = (SELECT ISNULL(Count(UserID),0) FROM  #CurrentYearOffboardtempCount) 
				SET @PYearCount = (SELECT ISNULL(Count(UserID),0) FROM  #PreYearOffboardtempCount)
				 
				IF(@CurrentYearCount = 0 AND @PYearCount > 0)
				    BEGIN
					 INSERT INTO #CurrentYearOffboardtempCount (UserID,Username,Years,TimelyOffBoarding,ReturnOfAssests, TerminationOfBenefits, Documentation,TotalCount)
					 SELECT @UserID,UM.DisplayUserName,DATEPART(YEAR,@EndDate),0,0,0,0,1
				      FROM UserMaster UM WITH (NOLOCK)
				      WHERE UM.UserID=@UserID

				    END
				IF(@PYearCount = 0 AND @CurrentYearCount > 0)
				    BEGIN
					 INSERT INTO #PreYearOffboardtempCount   (UserID,Username,Years,TimelyOffBoarding,ReturnOfAssests, TerminationOfBenefits, Documentation,TotalCount)
					 SELECT @UserID,UM.DisplayUserName,DATEPART(YEAR,@EndDate),0,0,0,0,1
				      FROM UserMaster UM WITH (NOLOCK)
				      WHERE UM.UserID=@UserID
				    END
				--END--

	   --------FINAL QUERY ------

	   --------START --------

		   SELECT  DISTINCT UM.DisplayUserName,
                    CAST(T.UserID AS INT) as UserID,
				CAST (ISNULL(T.TimelyOffBoarding, 0) AS decimal(5,2)) AS TimelyOffBoarding,
                    CAST(70 AS decimal(5,2)) AS GoalTimelyOffBoarding,
                    CAST ((ISNULL(T.TimelyOffBoarding, 0) * 100 / 70) AS decimal(5,2)) AS AchievementVsGoalTimelyOffBoarding,
				CAST (ISNULL(T.ReturnOfAssests, 0) AS decimal(5,2)) AS ReturnOfAssests,
                    CAST(70 AS decimal(5,2)) AS GoalReturnOfAssests,
                    CAST ((ISNULL(T.ReturnOfAssests, 0) * 100 / 70) AS decimal(5,2)) AS AchievementVsGoalReturnOfAssests,
				CAST (ISNULL(T.TerminationOfBenefits, 0) AS decimal(5,2)) AS TerminationOfBenefits,
                    CAST(70 AS decimal(5,2)) AS GoalTerminationOfBenefits,
                    CAST ((ISNULL(T.TerminationOfBenefits, 0) * 100 / 70) AS decimal(5,2)) AS AchievementVsGoalTerminationOfBenefits,
				CAST (ISNULL(T.Documentation, 0) AS decimal(5,2)) AS Documentation,
                    CAST(70 AS decimal(5,2)) AS GoalDocumentation,
                    CAST ((ISNULL(T.Documentation, 0) * 100 / 70) AS decimal(5,2)) AS AchievementVsGoalDocumentation,
				CAST(ISNULL(T.TotalCount, 0) AS decimal(5,2)) as TotalCount,
                    CAST(DATEPART(Year,@EndDate) AS Varchar)AS Years,
                    CAST(@StartDate as datetime) KPIStartDate,
                    CAST(@EndDate as datetime) KPIEndDate,
				@Kpitype as  KPITypeID,
				@ReportTypeID as  ReportTypeID
		   FROM UserMaster UM WITH (NOLOCK)
                  LEFT JOIN UserRoles UR WITH (NOLOCK) ON UM.UserID = UR.UserID
                  --LEFT JOIN UserReportAuthority URA WITH (NOLOCK) ON URA.UserID = UM.UserID
                  LEFT JOIN #CurrentYearOffboardtempCount T WITH (NOLOCK) ON T.UserID = UM.UserID
             WHERE T.UserID = @UserID
		   
		   
		   UNION ALL  


		   SELECT  DISTINCT UM.DisplayUserName,
                    CAST(T.UserID AS INT) as UserID,
				CAST (ISNULL(T.TimelyOffBoarding, 0) AS decimal(5,2)) AS TimelyOffBoarding,
                    CAST(70 AS decimal(5,2)) AS GoalTimelyOffBoarding,
                    CAST ((ISNULL(T.TimelyOffBoarding, 0) * 100 / 70) AS decimal(5,2)) AS AchievementVsGoalTimelyOffBoarding,
				CAST (ISNULL(T.ReturnOfAssests, 0) AS decimal(5,2)) AS ReturnOfAssests,
                    CAST(70 AS decimal(5,2)) AS GoalReturnOfAssests,
                    CAST ((ISNULL(T.ReturnOfAssests, 0) * 100 / 70) AS decimal(5,2)) AS AchievementVsGoalReturnOfAssests,
				CAST (ISNULL(T.TerminationOfBenefits, 0) AS decimal(5,2)) AS TerminationOfBenefits,
                    CAST(70 AS decimal(5,2)) AS GoalTerminationOfBenefits,
                    CAST ((ISNULL(T.TerminationOfBenefits, 0) * 100 / 70) AS decimal(5,2)) AS AchievementVsGoalTerminationOfBenefits,
				CAST (ISNULL(T.Documentation, 0) AS decimal(5,2)) AS Documentation,
                    CAST(70 AS decimal(5,2)) AS GoalDocumentation,
                    CAST ((ISNULL(T.Documentation, 0) * 100 / 70) AS decimal(5,2)) AS AchievementVsGoalDocumentation,
				CAST(ISNULL(T.TotalCount, 0) AS decimal(5,2)) as TotalCount,
                    CAST(DATEPART(Year,@PYearEndDate) AS Varchar)AS Years,
                    CAST(@PYearStartDate as datetime) KPIStartDate,
                    CAST(@PYearEndDate as datetime) KPIEndDate,
				@Kpitype as  KPITypeID,
				@ReportTypeID as  ReportTypeID
		   FROM UserMaster UM WITH (NOLOCK)
                  LEFT JOIN UserRoles UR WITH (NOLOCK) ON UM.UserID = UR.UserID
                  LEFT JOIN #PreYearOffboardtempCount T WITH (NOLOCK) ON T.UserID = UM.UserID
             WHERE T.UserID = @UserID

	   ---------END----------

SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

