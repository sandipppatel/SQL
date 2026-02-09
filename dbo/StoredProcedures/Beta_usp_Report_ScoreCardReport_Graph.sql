CREATE PROCEDURE [Beta_usp_Report_ScoreCardReport_Graph]
	-- =============================================
	-- Author: Sweta Rana
	-- Create date	: 15-7-2021
	-- Description	: Get ScoreCard Report 
	--Parameters	: Exec [Beta_usp_Report_ScoreCardReport_Graph ]	1,20,7,39,'2017-01-01 00:00:00','2017-03-31 00:00:00',1

	-- ============================================= 	
	@PageNo INT = 1
	,@PageSize INT = 20
	,@MSPID INT=0
	,@ClientID INT = 0---191 --- 39 ---- J & J
	,@StartDate DATETIME = NULL-- '2017-01-01 00:00:00'
	,@EndDate DATETIME =  NULL--'2017-03-31 00:00:00'
	,@CompanyID TINYINT = 1
	
AS
BEGIN
	BEGIN TRY
			SET NOCOUNT ON;
			
		
	IF @PageSize IS NULL
			SET @PageSize = 100

		DECLARE @firstRecord INT, @TCount INT = 0
	 	SET @firstRecord = (@pageNo - 1) * @pageSize  
		 

		IF @StartDate IS NULL
		BEGIN
			SET @StartDate = dateadd(month, - 6, GETDATE())
		END

		IF @EndDate IS NULL
		BEGIN
			SET @EndDate = GETDATE()
		END;


	IF OBJECT_ID('tempdb..#Scores') IS NOT NULL
	BEGIN
		DROP TABLE #Scores
	END
	
	IF OBJECT_ID('tempdb..#TempScores') IS NOT NULL
	BEGIN
		DROP TABLE #TempScores
	END

	CREATE TABLE #Scores(
	StartDate date,
	EndDate date,
	ClientID int ,
	CompanyName varchar(2000),	
	ResponseRate decimal(8,2),
	ResponseScore decimal(8,2),
	ShortlistRate decimal(8,2),
	ShortlistScore decimal(8,2),
	InterviewRate decimal(8,2),
	InterviewScore decimal(8,2),
	HitRate decimal(8,2),
	HitScore decimal(8,2),
	FalseStartRate decimal(8,2),
	FalseStartScore decimal(8,2),
	AssignmentCompletionRate decimal(8,2),
	AssignmentCompletionScore decimal(8,2),
	CompetitivenessRate decimal(8,2),
	CompetitivenessScore decimal(8,2),
	IsResponseScoreAchieved decimal(8,2),
	IsShortlistScoreAchieved decimal(8,2),
	IsInterviewScoreAchieved decimal(8,2),
	IsHitRScoreAchieved decimal(8,2),
	IsFalseStartScoreAchieved decimal(8,2),
	IsAssignmentCompletionScoreAchieved decimal(8,2),
	IsCompetitivenessScoreAchieved decimal(8,2),
	MSPID INT,
	TotalScore decimal(8,2),
	MSPName varchar(50),
	TotalCount INT,
)
	
	CREATE TABLE #TempScores(
	ClientID int ,
	CompanyName varchar(2000),
	ResponseRate decimal(8,2),
	ResponseScore decimal(8,2),
	ShortlistRate decimal(8,2),
	ShortlistScore decimal(8,2),
	InterviewRate decimal(8,2),
	InterviewScore decimal(8,2),
	HitRate decimal(8,2),
	HitScore decimal(8,2),
	FalseStartRate decimal(8,2),
	FalseStartScore decimal(8,2),
	AssignmentCompletionRate decimal(8,2),
	AssignmentCompletionScore decimal(8,2),
	CompetitivenessRate decimal(8,2),
	CompetitivenessScore decimal(8,2),	
	IsResponseScoreAchieved decimal(8,2),
	IsShortlistScoreAchieved decimal(8,2),
	IsInterviewScoreAchieved decimal(8,2),
	IsHitRScoreAchieved decimal(8,2),
	IsFalseStartScoreAchieved decimal(8,2),
	IsAssignmentCompletionScoreAchieved decimal(8,2),
	IsCompetitivenessScoreAchieved decimal(8,2),
	MSPID INT,
	TotalScore decimal(8,2),
	MSPName varchar(50),
	TotalCount INT,
)

	DECLARE @DaysDiff INT=0
	DECLARE @SearchType varchar(250)
	DECLARE @PrevStartDate DATE ,@PreEndDate DATE

	SET @DaysDiff=DATEDIFF(day, @StartDate, @EndDate);

	
	DECLARE @Max INT=4
	DECLARE @Min INT=0
	WHILE(@Min < @Max)
	BEGIN
	--Days Diffrence
	IF(@DaysDiff=0 )
		BEGIN
		
			SET @PrevStartDate=DATEADD (day, -@Min, @StartDate)
			SET @PreEndDate=DATEADD(day,-1,DATEADD (day, -@Min, @EndDate))

			INSERT INTO #TempScores
			EXEC Beta_usp_Report_ScoreCardReport @PageNo,@PageSize,@MSPID,@ClientID,@PrevStartDate,@PreEndDate,@CompanyID

			INSERT INTO #Scores
			SELECT @PrevStartDate,@PreEndDate,* From #TempScores

			DELETE  from #TempScores

			SET @Min=@Min+1
		END

	ELSE IF(@DaysDiff=6) --Week Diffrence
		BEGIN
				SET @PrevStartDate=DATEADD (Week, -@Min, @StartDate)
				SET @PreEndDate=DATEADD (Week, -@Min, @EndDate)		

			INSERT INTO #TempScores
			EXEC Beta_usp_Report_ScoreCardReport @PageNo,@PageSize,@MSPID,@ClientID,@PrevStartDate,@PreEndDate,@CompanyID

			INSERT INTO #Scores
			SELECT @PrevStartDate,@PreEndDate,* From #TempScores

			DELETE  from #TempScores

			SET @Min=@Min+1
	END
	ELSE IF (@DaysDiff=27 OR @DaysDiff=28 OR @DaysDiff=29 OR @DaysDiff=30 OR @DaysDiff=31) -- Month
		BEGIN
			SET @PrevStartDate=DATEADD (month, -@Min, @StartDate)
			SET @PreEndDate=DATEADD(day,-1,DATEADD (month, -@Min, @EndDate))

			INSERT INTO #TempScores
			EXEC Beta_usp_Report_ScoreCardReport @PageNo,@PageSize,@MSPID,@ClientID,@PrevStartDate,@PreEndDate,@CompanyID

			INSERT INTO #Scores
			SELECT @PrevStartDate,@PreEndDate,* From #TempScores

			DELETE  from #TempScores

			SET @Min=@Min+1
	END
	ELSE IF (@DaysDiff> 31 AND @DaysDiff< 92) -- Quater
		BEGIN
			SET @PrevStartDate=DATEADD(qq, DATEDIFF(qq, 0,@StartDate) -@Min, 0)-- First day of last quarter
			SET @PreEndDate=DATEADD(day,-1,DATEADD(qq, 1, DATEADD(qq, DATEDIFF(qq, 0, @PrevStartDate), 0)))		
			INSERT INTO #TempScores
			EXEC Beta_usp_Report_ScoreCardReport @PageNo,@PageSize,@MSPID,@ClientID,@PrevStartDate,@PreEndDate,@CompanyID

			INSERT INTO #Scores
			SELECT @PrevStartDate,@PreEndDate,* From #TempScores

			DELETE  from #TempScores

			SET @Min=@Min+1
	END
	ELSE IF(@DaysDiff > 92) --Year
		BEGIN
			BEGIN
			SET @PrevStartDate=DATEADD(year, DATEDIFF(year, 0,@StartDate) -@Min, 0)-- First day of last quarter
			SET @PreEndDate=DATEADD(day,-1,DATEADD(year, 1, DATEADD(year, DATEDIFF(year, 0, @PrevStartDate), 0)))	
									
			INSERT INTO #TempScores
			EXEC Beta_usp_Report_ScoreCardReport @PageNo,@PageSize,@MSPID,@ClientID,@PrevStartDate,@PreEndDate,@CompanyID

			INSERT INTO #Scores
			SELECT @PrevStartDate,@PreEndDate,* From #TempScores

			DELETE  from #TempScores

			SET @Min=@Min+1
	END
		END
	END

	SELECT * FROM #Scores

	DROP Table #Scores
	DROP Table #TempScores

END TRY
	BEGIN CATCH
		IF (@@ERROR<>0)
		BEGIN 
			EXEC uspErrorHandling
		End	
	END CATCH;
END

GO

