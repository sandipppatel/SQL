

CREATE PROCEDURE [Usp_Report_UserInOutTime]
	/*
	Author: Haresh 
	Created On : 29-08-2015
	Decription : Summary Report of User In and Our detials...
	Parameters : Exec [Usp_UserInOutTime_report]  1, 20,NULL, '2015-07-01 00:00:00'  , '2015-08-31 00:00:00'
*/
	@PageNo INT = 1
	,@PageSize INT = 20
	,@UserID INT = NULL
	,@StartDate VARCHAR(20) = NULL
	,@EndDate VARCHAR(20) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		IF @PageSize IS NULL
			SET @PageSize = 10

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		IF @UserID = 0
			SET @UserID = NULL;

			
		;WITH tmp
		AS (
			SELECT SUM(DATEDIFF(second,OutTime,InTime)) AS TotalBreak,
				UserID
				,CONVERT(VARCHAR, OutTime, 12) AS OutTime				
			FROM UserBreakTime UBT WITH (NOLOCK)
			WHERE UBT .UserID = ISNULL(@UserID, UBT .UserID)
				AND CONVERT(VARCHAR, UBT .InTime, 12) >= isnull(CONVERT(VARCHAR(6), convert(DATE, @StartDate), 12), CONVERT(VARCHAR, UBT .InTime, 12))
				AND CONVERT(VARCHAR, UBT .InTime, 12) <= isnull(CONVERT(VARCHAR(6), convert(DATE, @EndDate), 12), CONVERT(VARCHAR, UBT .InTime, 12))
			
			GROUP BY UserID
				,CONVERT(VARCHAR, OutTime, 12)
			)

			
			,final
		AS (
			SELECT ROW_NUMBER() OVER (
					ORDER BY ut.UserID
						,ut.InTime ASC
					) AS RecordNo
				,ut.UserID
				,CONVERT(VARCHAR(10), ut.InTime, 101) AS DateOnly
				,CONVERT(VARCHAR(5), ut.InTime, 108) + ' ' + substring(CONVERT(VARCHAR(19), ut.InTime, 100), 18, 2) AS InTime
				,CONVERT(VARCHAR(5), ut.OutTime, 108) + ' ' + substring(CONVERT(VARCHAR(19), ut.OutTime, 100), 18, 2) AS OutTime
				,RIGHT('0' + CAST(DATEDIFF(Minute, ut.InTime, ut.OutTime) / 60 AS VARCHAR(10)), 2) + ':' + RIGHT('0' + CAST(DATEDIFF(Minute, ut.InTime, ut.OutTime) % 60 AS VARCHAR(2)), 2) AS TotalHours
				,convert(varchar(10), dateadd(second, tm.TotalBreak, 0), 108) as TotalBreak
				,UM.DisplayUserName
			FROM UserAttendance ut WITH (NOLOCK)
			LEFT JOIN tmp tm ON CONVERT(VARCHAR, UT.InTime, 12) = tm.OutTime
				AND tm.UserID = ut.UserID
			LEFT JOIN UserMaster UM WITH (NOLOCK) ON ut.UserID = UM.UserID
			WHERE ut.UserID = ISNULL(@UserID, ut.UserID)
				AND CONVERT(VARCHAR, ut.InTime, 12) >= isnull(CONVERT(VARCHAR(6), convert(DATE, @StartDate), 12), CONVERT(VARCHAR, UT.InTime, 12))
				AND CONVERT(VARCHAR, ut.InTime, 12) <= isnull(CONVERT(VARCHAR(6), convert(DATE, @EndDate), 12), CONVERT(VARCHAR, UT.InTime, 12))
			)
		SELECT *
			,(
				SELECT COUNT(0)
				FROM final
				) AS TotalCount
		FROM final ut
		ORDER BY ut.UserID
			,CONVERT(VARCHAR, ut.DateOnly, 12) ASC OFFSET @firstRecord Rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

