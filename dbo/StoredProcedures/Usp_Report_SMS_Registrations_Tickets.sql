CREATE PROCEDURE [Usp_Report_SMS_Registrations_Tickets]
-- =============================================
--		Author : Sunil Jadhav
-- Create date : 13-11-2024
-- Description : [Usp_Report_SMS_Registrations_Tickets] 
--==============================================
--DECLARE
@StartDate DATETIME = NULL,
@EndDate  DATETIME = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		-- Count of SMS sent and received
		SELECT 
			COUNT(CASE WHEN IsSMSReceiveOrSend = 1 THEN 1 END) AS SMSSentCount,
			COUNT(CASE WHEN IsSMSReceiveOrSend = 0 THEN 1 END) AS SMSReceivedCount
		FROM SMSmaster WITH (NOLOCK)
		WHERE SMSDateTime BETWEEN @StartDate AND @EndDate;

		-- Dynamic pivot for Registrations counts
		DECLARE @Columns NVARCHAR(MAX);
		DECLARE @SQL NVARCHAR(MAX);

		SELECT @Columns = STRING_AGG(QUOTENAME(PortalNameText), ', ')
		FROM PortalNameMaster;

		SET @SQL = '
		SELECT * 
		FROM (
			SELECT 
				PNM.PortalNameText,
				CM.CandidateID
			FROM candidateMaster CM WITH (NOLOCK)
			INNER JOIN CandidatePortal CP WITH (NOLOCK) ON CM.CandidateId = CP.CandidateID
			INNER JOIN PortalNameMaster PNM WITH (NOLOCK) ON CP.PortalNameID = PNM.PortalNameID
			WHERE CM.CreatedDate BETWEEN @StartDate AND @EndDate
		) AS SourceTable
		PIVOT (
			COUNT(CandidateID) 
			FOR PortalNameText IN (' + @Columns + ')
		) AS PivotTable
		ORDER BY 1;';

		-- Execute dynamic SQL with date parameters
		EXEC sp_executesql @SQL, N'@StartDate DATETIME, @EndDate DATETIME', @StartDate, @EndDate;

		-- Tickets created count
		SELECT 
			COUNT(1) AS TicketsCreated 
		FROM CASEmgt.DBO.Request WITH (NOLOCK)
		WHERE CreatedOn BETWEEN @StartDate AND @EndDate;

		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
END;

GO

