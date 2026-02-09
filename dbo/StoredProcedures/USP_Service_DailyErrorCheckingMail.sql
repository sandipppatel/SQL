
CREATE PROCEDURE [USP_Service_DailyErrorCheckingMail]
	-- ============================================================ -- 
	--	CREATED BY		:	SHAILESH DESAI
	--	Description		:	Fetch the daily Error Checking Mail.
	--  Parameters		:   Exec USP_Service_DailyErrorCheckingMail
	-- ============================================================ -- 
AS
BEGIN
SET NOCOUNT ON;

DECLARE @bodyMsg nvarchar(max)
DECLARE @subject nvarchar(max)
DECLARE @tableHTML nvarchar(max)
DECLARE @Table NVARCHAR(MAX) = ''
DECLARE @tableHTML1 nvarchar(max)
DECLARE @Table1 NVARCHAR(MAX) = ''


		;With CTE
		AS
		(
		Select
		Errors = (SELECT Count(*) from Errors WITH(NOLOCK) WHERE CAST(ErrorDateTime AS DATE) = CAST(GETDATE() AS DATE))

		,Errorhandling = (SELECT Count(*) from Errorhandling WITH(NOLOCK) WHERE CAST(Time_Stamp AS DATE) = CAST(GETDATE() AS DATE))

		,Errorservice = (SELECT Count(*) from errorservice WITH(NOLOCK) WHERE CAST(CreateDate AS DATE) = CAST(GETDATE() AS DATE))		
		)

		Select CAST(GetDate() AS DATE) AS [DATE],Errors,Errorhandling,Errorservice
		into #tmp FROM CTE

	IF (SELECT COUNT(1) FROM #tmp) > 0
		BEGIN
			SELECT @Table = @Table +'<tr style="background-color: #ffffff;">' +
				'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ CAST([DATE] AS varchar(15))+ '</td>' +
				'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ CAST(Errors AS varchar(15)) + '</td>' +
				'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ CAST(Errorhandling AS varchar(15)) + '</td>' +
				'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ CAST(Errorservice AS varchar(15)) + '</td>' +				
				'</tr>'
			FROM #tmp
			
			SET @tableHTML =
				N'<table border="1"align="center" cellpadding="2" cellspacing="0" style=”color:purple;font-family:arial,helvetica,sans-serif;text-align:center;" >' +
				N'<tr style ="font-size: 14px;font-weight: normal;background: #b9c9fe;">
				<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Date</th>
				<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Errors</th>
				<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Errorhandling</th>
				<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Errorservice</th>				
				</tr>' + @Table +	N'</table>'
				

				SELECT Er_Procedure,count(0) AS cnt INTO #tmprecord from Errorhandling WITH(NOLOCK) 
				WHERE CAST(Time_Stamp AS DATE) BETWEEN  CAST(GETDATE() AS DATE) AND  CAST(GETDATE() AS DATE) Group By Er_Procedure

				SELECT @Table1 = @Table1 +'<tr style="background-color: #ffffff;">' +
				'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ CAST(Er_Procedure AS varchar(250))+ '</td>' +
				'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ CAST(cnt AS varchar(15)) + '</td>' +							
				'</tr>'
			FROM #tmprecord
			
			SET @tableHTML1 =
				N'<table border="1"align="center" cellpadding="2" cellspacing="0" style=”color:purple;font-family:arial,helvetica,sans-serif;text-align:center;" >' +
				N'<tr style ="font-size: 14px;font-weight: normal;background: #b9c9fe;">
				<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Er_Procedure</th>
				<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">count</th>							
				</tr>' + @Table1 +	N'</table>'

			SELECT @tableHTML + '<br/><br/>' + @tableHTML1 as html
		END
		
		DROP TABLE #tmp
		DROP TABLE #tmprecord

SET NOCOUNT OFF;
END

GO

