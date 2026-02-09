

CREATE PROCEDURE [dbo].[USP_Service_DailyDeliveryFailureMail]
	-- ============================================================ -- 
	--	CREATED BY		:	SHAILESH DESAI
	--	Description		:	Fetch the daily Daily Delivery Failure Mail.
	--  Parameters		:   Exec USP_Service_DailyDeliveryFailureMail
	-- ============================================================ -- 
AS
BEGIN
SET NOCOUNT ON;

DECLARE @bodyMsg nvarchar(max)
DECLARE @subject nvarchar(max)
DECLARE @tableHTML nvarchar(max)
DECLARE @Table NVARCHAR(MAX) = ''

		;With CTE
		AS
		(
		Select
		Undeliverable = (Select  Count(*) AS Undeliverable from EmailReceiveFromSvcMaster WITH(NOLOCK)
		Where EmailSubject LIKE '%Undeliverable%'
		AND CAST(EmailActualDate AS DATE) = CAST(GETDATE() AS DATE)
		AND EmailFrom NOT LIKE '%rangam.com%')

		,DeliveryDelay = (Select Count(*) AS 'Delivery Delay' from EmailReceiveFromSvcMaster WITH(NOLOCK)
		Where EmailSubject LIKE '%Delivery delay%'
		AND CAST(EmailActualDate AS DATE) = CAST(GETDATE() AS DATE))

		,TotalSentEmails = (Select Count(1) as TotalSentEmails
							FROM EmailToCandidateTxn ECT WITH(NOLOCK) 
							  INNER JOIN EmailToCandidate  EC  WITH(NOLOCK)  on ECT.EmailToCandidateID = EC.EmailToCandidateID
							  Left Outer Join RequirementMaster RM WITH(NOLOCK) on RM.RequirementID = EC.RequirementID
							  Left JOIN  EmailToCandidateReadFlag ECR WITH(NOLOCK) ON ECT.EmailToCandidateTxnID = ECR.EmailToCandidateTxnID
							  Left Outer Join vw_CandidateBasicDetail CM WITH(NOLOCK) on CM.CandidateID = ECT.CandidateID
							WHERE CAST(EmailSentDate  as DATE) BETWEEN CAST(GETDATE() AS DATE) and CAST(GETDATE() AS DATE)
							) 
		,TotalReadEmails = (Select Count(1) as TotalReadEmails
							FROM EmailToCandidateTxn ECT WITH(NOLOCK) 
							  INNER JOIN EmailToCandidate  EC  WITH(NOLOCK)  on ECT.EmailToCandidateID = EC.EmailToCandidateID
							  Left Outer Join RequirementMaster RM WITH(NOLOCK) on RM.RequirementID = EC.RequirementID
							  Left JOIN  EmailToCandidateReadFlag ECR WITH(NOLOCK) ON ECT.EmailToCandidateTxnID = ECR.EmailToCandidateTxnID
							  Left Outer Join vw_CandidateBasicDetail CM WITH(NOLOCK) on CM.CandidateID = ECT.CandidateID
							WHERE CAST(EmailSentDate  as DATE) BETWEEN CAST(GETDATE() AS DATE) and CAST(GETDATE() AS DATE)
							AND ECR.EmailReadDate IS NOT NULL)
		)

		Select GetDate() AS [DATE],Undeliverable,DeliveryDelay,TotalSentEmails,TotalReadEmails
		into #tmp FROM CTE

	IF (SELECT COUNT(1) FROM #tmp) > 0
		BEGIN
			SELECT @Table = @Table +'<tr style="background-color: #ffffff;">' +
				'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ CAST([DATE] AS varchar(15))+ '</td>' +
				'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ CAST(Undeliverable AS varchar(15)) + '</td>' +
				'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ CAST(DeliveryDelay AS varchar(15)) + '</td>' +
				'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ CAST(TotalSentEmails AS varchar(15)) + '</td>' +
				'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ CAST(TotalReadEmails AS varchar(15)) + '</td>' +
				'</tr>'
			FROM #tmp
			
			SET @tableHTML =
				N'<table border="1"align="center" cellpadding="2" cellspacing="0" style=”color:purple;font-family:arial,helvetica,sans-serif;text-align:center;" >' +
				N'<tr style ="font-size: 14px;font-weight: normal;background: #b9c9fe;">
				<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Date</th>
				<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Undeliverable</th>
				<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Delivery Delay</th>
				<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Sent Emails</th>
				<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Read Emails</th>
				</tr>' + @Table +	N'</table>'
				
			SELECT @tableHTML as html
		END
		
		DROP TABLE #tmp

SET NOCOUNT OFF;
END

GO

