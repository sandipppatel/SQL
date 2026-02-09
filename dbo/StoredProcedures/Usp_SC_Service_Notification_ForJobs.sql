
CREATE PROCEDURE[dbo].[Usp_SC_Service_Notification_ForJobs]
/*-- =============================================
-- Author:		Haresh Kyada
-- Create date: 06 JUN 2023
-- Description: send email notification to user for new and updated job from pfixer xml
---------------- HISTORY

Date		Author		Description
20231010	Haresh		Change template data field for new and updated jobs from pfizer workday integration
-- =============================================
-- Add the parameters for the stored procedure here	*/
@VmsXmlTxnID INT=0
AS
     BEGIN
         BEGIN TRY
           
		DECLARE @SiteUrl NVARCHAR(500)
		SELECT @SiteUrl=keyvalue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=1 AND KeyText='SourceAbled.ATS'
		DECLARE @bodyMsg nvarchar(max)
		DECLARE @Subject nvarchar(max)
		DECLARE @tableHTML nvarchar(max)
		DECLARE @TableInsert NVARCHAR(MAX) = ''
		DECLARE @TableUpdated NVARCHAR(MAX) = ''

		DECLARE @ClientName VARCHAR(250)
		DECLARE @CreatedBy INT=1

		SELECT ROW_NUMBER() OVER (
			ORDER BY S.RequirementID ASC
		) AS 'Rownum'
		,RM.RequirementID
		,RM.RequirementCode
		,CLM.ClientName
		,S.IsInserted
		,JobLocation=ISNULL(AD.MainAddress,'')
		,JobTitleText=ISNULL(JTM.JobTitleText,'')
		,OpenDate=ISNULL(FORMAT(RM.RequirementOpenDate,'MM/dd/yyyy') ,'')
		,CloseDate=ISNULL(FORMAT(RM.RequirementCloseTentativeDate,'MM/dd/yyyy') ,'')
		INTO #tmp 
		FROM RequirementEmailLog S WITH(NOLOCK)
			INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID= S.RequirementID
			INNER JOIN ClientMaster ClM WITH(NOLOCK) ON CLM.ClientID= RM.ClientID
			LEFT JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
			LEFT JOIN RequirementLocation RL WITH(NOLOCK) ON RL.RequirementID=RM.RequirementID
			LEFT JOIN vw_AddressDetail AD ON AD.AddressID=Rl.AddressID
			INNER JOIN VmsXmlTxnRequirementTxn vTxn WITH(NOLOCK)
				ON vTxn.RequirementID= S.RequirementID
			INNER JOIN VmsXmlTxn xt WITH(NOLOCK)
				ON xt.VmsXmlTxnID=vTxn.VmsXmlTxnID
		WHERE xt.VmsXmlTxnID=@VmsXmlTxnID

			IF (SELECT COUNT(0) FROM #tmp)>0
				BEGIN
					
					SELECT TOP 1 @ClientName=ClientName FROM #tmp
					
					SELECT  @Subject=TemplateTitle,@bodyMsg=TemplateFile FROM TemplateMaster WITH(NOLOCK) WHERE TemplateTitle = 'New job file from #ClientName#' 
					
					SELECT @TableInsert = @TableInsert +'<tr style="background-color: #ffffff;">' +
						'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;"><a href="'+@SiteUrl+'/Requirement/Details?q='+dbo.urlencode([dbo].[AESEncrypt]('id='+ltrim(rtrim(str(RequirementID)))))+'">' + RequirementCode+ '<a></td>' +
						'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ JobTitleText+ '</td>' +
						'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ JobLocation + '</td>' +
						'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ OpenDate+ '</td>' +
						'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ CloseDate+ '</td>' +
						'</tr>'
					FROM #tmp
					WHERE IsInserted=1
					
					SET @tableHTML =
						N'<table border="1"align="center" cellpadding="2" cellspacing="0" style=”color:purple;font-family:arial,helvetica,sans-serif;text-align:center;" >' +
						N'<tr style ="font-size: 14px;font-weight: normal;background: #b9c9fe;">
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Job Code</th>
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Job Title</th>
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Location</th>
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Open Date</th>
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Close Date</th></tr>' + @TableInsert +	N'</table>'
				
					SET  @bodyMsg=REPLACE(@bodyMsg,'#ListOfAdded#',ISNULL(@tableHTML,''))
					
					
					SET @tableHTML=''
					
					SELECT @TableUpdated = @TableUpdated +'<tr style="background-color: #ffffff;">' +
						'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;"><a href="'+@SiteUrl+'/Requirement/Details?q='+dbo.urlencode([dbo].[AESEncrypt]('id='+ltrim(rtrim(str(RequirementID)))))+'">' + RequirementCode+ '<a></td>' +
						'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ JobTitleText+ '</td>' +
						'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ JobLocation + '</td>' +
						'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ OpenDate+ '</td>' +
						'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ CloseDate+ '</td>' +
						'</tr>'
					FROM #tmp
					WHERE IsInserted=0
					
					

					
					SET @tableHTML =
						N'<table border="1"align="center" cellpadding="2" cellspacing="0" style=”color:purple;font-family:arial,helvetica,sans-serif;text-align:center;" >' +
						N'<tr style ="font-size: 14px;font-weight: normal;background: #b9c9fe;">
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Job Code</th>
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Job Title</th>
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Location</th>
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Open Date</th>
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Close Date</th></tr>' + @TableUpdated +	N'</table>'
				
						

					SELECT @bodyMsg=REPLACE(@bodyMsg,'#ListOfUpdated#',ISNULL(@tableHTML,''))
								
					
					SELECT @Subject=REPLACE(@Subject,'#ClientName#',ISNULL(@ClientName,''))

					SELECT @bodyMsg=REPLACE(@bodyMsg,'#ClientName#',ISNULL(@ClientName,''))
					
					IF (@bodyMsg IS NOT NULL)
						BEGIN
							DECLARE @Email VARCHAR(255)='haresh@rangam.com;pradeepmohanta@rangam.com;brett@rangam.com'
							DECLARE @EmailNotificationToUserID INT;
							EXEC usp_IU_EmailNotificationToUser @EmailTo = @Email
								,@EmailBCC = NULL
								,@EmailCC = NULL
								,@EmailSubject = @Subject
								,@EmailBody = @bodyMsg
								,@FromEmailID = 1
								,@SenderUserID = @CreatedBy
								,@ID = @EmailNotificationToUserID OUTPUT;
						END;
						select 1
				END				
			DROP TABLE #tmp
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

